{
  config,
  lib,
  pkgs,
  ...
}:
let
  colour = name: lib.removePrefix "#" config.desktop.theme.palette.${name}.hex;
  fishColors = {
    fish_color_autosuggestion = colour "overlay0";
    fish_color_cancel = colour "red";
    fish_color_command = colour "blue";
    fish_color_comment = "${colour "rosewater"} --italics";
    fish_color_cwd = colour "green";
    fish_color_cwd_root = colour "red";
    fish_color_end = colour "peach";
    fish_color_error = colour "red";
    fish_color_escape = colour "pink";
    fish_color_history_current = "${colour "text"} --bold";
    fish_color_host = colour "teal";
    fish_color_host_remote = colour "yellow";
    fish_color_keyword = colour "mauve";
    fish_color_match = "${colour "peach"} --background=${colour "surface1"}";
    fish_color_normal = colour "text";
    fish_color_operator = colour "sky";
    fish_color_option = colour "peach";
    fish_color_param = colour "lavender";
    fish_color_quote = colour "green";
    fish_color_redirection = colour "pink";
    fish_color_search_match = "${colour "text"} --background=${colour "surface1"}";
    fish_color_selection = "${colour "text"} --background=${colour "surface2"}";
    fish_color_status = colour "red";
    fish_color_user = colour "green";
    fish_color_valid_path = "${colour "text"} --underline";
    fish_pager_color_background = "--background=${colour "base"}";
    fish_pager_color_completion = colour "text";
    fish_pager_color_description = colour "subtext0";
    fish_pager_color_prefix = "${colour "blue"} --bold";
    fish_pager_color_progress = "${colour "overlay1"} --background=${colour "surface0"}";
    fish_pager_color_selected_background = "--background=${colour "surface1"}";
    fish_pager_color_selected_completion = colour "text";
    fish_pager_color_selected_description = colour "subtext1";
    fish_pager_color_selected_prefix = "${colour "blue"} --bold";
  };
  os-neo = pkgs.writeShellScriptBin "os-neo" "${pkgs.neo}/bin/neo -D -f 120 -F -c ${config.desktop.neo.colour}";
  plugin = x: {
    name = x;
    src = pkgs.fishPlugins.${x}.src;
  };
  projectIgnores = pkgs.writeText "project-ignores" ''
    /.cache/
    /.config/
    /.local/
    .claude/
  '';
in
{
  config = {
    home.activation.projectIgnores = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if [ ! -e "${config.home.homeDirectory}/.projects" ] && [ ! -L "${config.home.homeDirectory}/.projects" ]; then
        run install -m 644 ${projectIgnores} "${config.home.homeDirectory}/.projects"
      fi
    '';
    home.packages = with pkgs; [
      grc
      neo
    ];
    programs.fish = {
      enable = true;
      functions = {
        echod = ''
          if test -n "$DEBUG"
            echo "$argv"
          end
        '';
        git_fixup = ''
          commandline "git commit --fixup "
          _fzf_search_git_log
          commandline -i " "
        '';
        # git status for file at path $argv1, useful for fzf preview.
        git_preview = ''
          set -l path (string replace '~' $HOME $argv[1])
          ${pkgs.git}/bin/git -C $path -c color.status=always status -b -s
          echo
          ${pkgs.lsd}/bin/lsd --color always --icon always $path
        '';
        # Run command in a tmux popup if within tmux, else run it normally.
        in_tmux_popup = ''
          echod "in_tmux_popup: $argv"
          set wd (pwd)
          echod "in_tmux_popup: pwd: $wd"
          if test -n "$TMUX"
            set -l popup_env
            if test -n "$TMUX_PICKER_PANE"
              set popup_env -e "TMUX_PICKER_SESSION=$TMUX_PICKER_SESSION" \
                -e "TMUX_PICKER_PANE=$TMUX_PICKER_PANE"
            end
            # tmux display-popup defaults to the directory of the tmux session
            # base or the client attachment point.
            tmux display-popup $popup_env -E -d "$wd" -w '90%' -h '90%' "$argv"
          else
            eval "$argv"
          end
        '';
        notify_countdown = ''
          argparse 'f/file=' 'h/help' 'm/message=' 's/sound' 't/time=' -- $argv
          or return
          if set -q _flag_help
            printf "Usage: notify_countdown [OPTIONS]\n\n"
            printf "Options:\n"
            printf "  -f, --file        Stop when file no longer exists\n"
            printf "  -h, --help        Show this help message\n"
            printf "  -m, --message STR Set the text string\n"
            printf "  -s, --sound       Play a sound every second\n"
            printf "  -t, --time VAL    Set the countdown seconds (e.g., 5)\n"
            return 0
          end
          function make_message --inherit-variable _flag_message
            string replace '{}' $argv[1] $_flag_message
          end
          function play_sound --inherit-variable _flag_sound
            if set -q _flag_sound
              paplay /usr/share/sounds/freedesktop/stereo/complete.oga & disown
            end
          end
          play_sound
          set -l id (notify-send -e --print-id (make_message $_flag_time))
          or return
          for i in (seq (math $_flag_time - 1) -1 1)
            sleep 1
            if set -q _flag_file
              if not test -e $_flag_file
                break
              end
            end

            play_sound
            set id (notify-send -e --print-id --expire-time=1100 --replace-id=$id (make_message $i))
            or return
          end
        '';
        # Select projects from home directory. Project format: '~/foo'.
        project_select = ''
          set -l ignore_paths
          set -l projects_path ~/.projects
          # Gitignore patterns rooted at the home directory.
          if test -f $projects_path
            set ignore_paths --ignore-file $projects_path
          end
          ${pkgs.fd}/bin/fd $ignore_paths '^\.git$' "$HOME" \
            --base-directory "$HOME" --unrestricted -t f -t d -x dirname \
            | string replace $HOME "~"
        '';
        tmux_open = ''
          set -lx TMUX_PICKER_SESSION "$TMUX_PICKER_SESSION"
          set -lx TMUX_PICKER_PANE "$TMUX_PICKER_PANE"
          if test -n "$TMUX"; and test -z "$TMUX_PICKER_PANE"
            set TMUX_PICKER_SESSION (${pkgs.tmux}/bin/tmux display-message -p '#{session_name}')
            set TMUX_PICKER_PANE (${pkgs.tmux}/bin/tmux display-message -p '#{pane_id}')
          end

          set -l selection (tmux_picker_entries \
            | ${pkgs.fzf}/bin/fzf --reverse --delimiter '\t' \
              --prompt 'Projects / sessions> ' --preview 'tmux_picker_preview {1} {2..}')
          test -n "$selection"; or return
          set -l entry (string split -m 1 \t -- "$selection")

          if test "$entry[1]" = session
            tmux_switch_or_attach "=$entry[2]"
            return
          end

          set -l project_path (string replace -r '^~/' "$HOME/" -- "$entry[2]")
          test -d "$project_path"; or return
          set -l project_name (path basename "$project_path" | string replace -a . _ | string replace -a : _)
          if not ${pkgs.tmux}/bin/tmux has-session -t "=$project_name" 2> /dev/null
            ${pkgs.tmux}/bin/tmux new-session -d -s "$project_name" -c "$project_path"
            or return
          end
          tmux_switch_or_attach "=$project_name"
        '';
        tmux_picker_entries = ''
          ${pkgs.tmux}/bin/tmux list-sessions -F '#{session_name}' 2> /dev/null \
            | string replace -r '^' 'session\t'
          project_select | string replace -r '^' 'project\t'
        '';
        tmux_picker_preview = ''
          if test "$argv[1]" = project
            git_preview "$argv[2]"
          else
            set -l target "=$argv[2]"
            if test "$argv[2]" = "$TMUX_PICKER_SESSION"
              set target "$TMUX_PICKER_PANE"
            end
            ${pkgs.tmux}/bin/tmux capture-pane -e -p -t "$target"
          end
        '';
        tmux_project_open = ''
          tmux_open
        '';
        tmux_switch_or_attach = ''
          if test -n "$TMUX"
            ${pkgs.tmux}/bin/tmux switch-client -t "$argv"
          else
            ${pkgs.tmux}/bin/tmux attach-session -t "$argv"
          end
        '';
        # Run the command in a new window with a background command iff TMUX_BG is
        # set AND we are within tmux, otherwise run the command normally.
        with_tmux_bg = ''
          set TMUX_BG ${os-neo}/bin/os-neo # Here for now..
          echod "TMUX: $TMUX"
          if test -n "$TMUX"; and test -n "$TMUX_BG";
            set bg_window_name "$argv[1]"
            echod "bg_window_name: $bg_window_name"

            set current_win (${pkgs.tmux}/bin/tmux display-message -p '#{session_name}:#{window_id}')
            echod "current_win: $current_win"
            set session_name (${pkgs.tmux}/bin/tmux display-message -p '#{session_name}')
            echod "session_name: $session_name"

            # Remove background on exit (only if inside tmux).
            function cleanup_bg --inherit-variable current_win --inherit-variable session_name --inherit-variable bg_window_name
              ${pkgs.tmux}/bin/tmux select-window -t "$current_win"
              ${pkgs.tmux}/bin/tmux kill-window -t "$session_name:$bg_window_name"
            end

            trap cleanup_bg INT TERM

            # Setup background (only if inside tmux).
            ${pkgs.tmux}/bin/tmux new-window -d -n "$bg_window_name" "$TMUX_BG"
            ${pkgs.tmux}/bin/tmux select-window -t "$bg_window_name"
          end

          in_tmux_popup "$argv[2]"
          echod "with_tmux_bg: command: $argv[2]"
          echod 'with_tmux_bg: command finished'

          # We check if the function exists (meaning we are in tmux) and run it.
          if functions -q cleanup_bg
            echod 'with_tmux_bg: cleaning up'
             cleanup_bg
             trap - INT TERM # Clear the trap so it doesn't run again
          end
        '';
      };
      shellAbbrs = {
        e = "emacs -nw";
        dr = "direnv reload";
        g = "git";
        gc = "git checkout";
        gd = "git diff";
        gf = "git_fixup";
        gl = "git log";
        gs = "git status";
        l = "eza";
        # Bat utilities.
        grep = "batgrep";
        man = "batman";
        watch = "batwatch";
      };
      plugins = map plugin [
        "autopair"
        "bang-bang"
        "done"
        "forgit"
        "fzf-fish"
        "grc"
        "humantime-fish"
        "z"
      ];
      shellInit = ''
        set -g fish_key_bindings fish_vi_key_bindings
        ${lib.concatStringsSep "\n" (
          lib.mapAttrsToList (name: value: "set -g ${name} ${value}") fishColors
        )}
        set fish_greeting
        # Prevent failure notifications persisting.
        set -g __done_notification_urgency_level_failure normal
      '';
      interactiveShellInit = ''
        # Remove annoying forgit abbreviation.
        abbr --erase gi
      '';
    };
    programs.fzf = {
      colors = {
        bg = lib.mkForce "-1"; # Use terminal background colour.
        "bg+" = lib.mkForce "-1"; # Use terminal background colour.
      };
      enable = true;
      enableFishIntegration = false; # Just for the config file. Prefer fzf.fish.
    };
  };
}
