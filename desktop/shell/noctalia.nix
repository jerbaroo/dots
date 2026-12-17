# Configure the Noctalia desktop shell.
{
  config,
  lib,
  noctalia,
  pkgs,
  ...
}:
let
  palette = config.desktop.theme.palette;
  color = name: palette.${name}.hex;
  shellScale = config.desktop.font.system.size / 14.0;
in
{
  imports = [ noctalia.homeModules.default ];

  config = lib.mkIf (config.desktop.shell.choice == "noctalia") {
    desktop.shell = {
      bar = "noctalia msg bar-toggle";
      brightnessDown = "noctalia msg brightness-down";
      brightnessUp = "noctalia msg brightness-up";
      clipboard = "noctalia msg panel-toggle clipboard";
      launcher = "noctalia msg panel-toggle launcher";
      mediaNext = "noctalia msg media next";
      mediaPrevious = "noctalia msg media previous";
      mediaToggle = "noctalia msg media toggle";
      notifications = "noctalia msg panel-toggle control-center notifications";
      reload = "noctalia msg config-reload";
      screenshot = "noctalia msg screenshot-region";
      setWallpaper = "noctalia msg wallpaper-set ${lib.escapeShellArg config.desktop.wallpaper}";
      settings = "noctalia msg settings-toggle";
      start = "noctalia";
      volumeDown = "noctalia msg volume-down";
      volumeMute = "noctalia msg volume-mute";
      volumeUp = "noctalia msg volume-up";
    };

    programs.noctalia = {
      customPalettes.Desktop = {
        dark = {
          error = color "red";
          hover = color "surface1";
          on_error = color "crust";
          on_hover = color "text";
          on_primary = color "crust";
          on_secondary = color "crust";
          on_surface = color "text";
          on_surface_variant = color "subtext0";
          on_tertiary = color "text";
          outline_variant = color "overlay0";
          primary = color config.desktop.theme.accent;
          secondary = color "peach";
          surface = color "crust";
          surface_container = color "surface0";
          tertiary = color "teal";
        };
        version = 2;
      };
      enable = true;
      package = noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ../noctalia/patch/noctalia-control-center-reanchor.patch ];
      });
      settings = {
        accessibility.font_scale = shellScale;
        accessibility.ui_scale = shellScale;
        bar.default = {
          background_opacity = 0.0;
          capsule = true;
          capsule_opacity = 0.85;
          capsule_padding = config.desktop.appearance.shellPadding;
          center = [ ];
          end = [
            "tray"
            "sysmon"
            "power_profile"
            "bluetooth"
            "network"
            "brightness"
            "volume"
            "media"
            "control-center"
            "notifications"
            "session"
            "clock"
          ];
          # Full-width bar.
          margin_ends = 0;
          # Looks weird on full-width bar.
          radius = 0;
          # Fixes issue with bar overlapping windows.
          shadow = false;
          scale = shellScale;
          start = [ "workspaces" ];
          widget_spacing = config.desktop.appearance.shellSpacing;
        };
        brightness.enable_ddcutil = true;
        control_center = {
          sidebar = "none";
          sidebar_section = "none";
        };
        idle.behavior = {
          lock = {
            action = "lock";
            enabled = true;
            timeout = config.desktop.lock.timeout;
          };
          screen-off = {
            action = "screen_off";
            enabled = true;
            timeout = config.desktop.idle.screenOffTimeout;
          };
          suspend = {
            action = "lock_and_suspend";
            enabled = true;
            timeout = config.desktop.idle.suspendTimeout;
          };
        };
        shell.corner_radius_scale = config.desktop.appearance.shellRounding / 12.0;
        shell.font_family = config.desktop.font.system.name;
        shell.panel = {
          control_center_position = "top_right";
          open_near_click_control_center = true;
          open_near_click_session = true;
          session_position = "top_right";
          transparency_mode = "soft";
        };
        shell.screenshot = {
          copy_to_clipboard = false;
          pipe_command = "${pkgs.swappy}/bin/swappy -f -";
          pipe_to_command = true;
          save_to_file = false;
        };
        theme = {
          custom_palette = "Desktop";
          source = "custom";
        };
        wallpaper.default.path = config.desktop.wallpaper;
        widget.bluetooth.actions.left = "panel-toggle control-center bluetooth";
        widget.brightness.actions.left = "panel-toggle control-center monitor";
        widget.brightness.show_when_unavailable = true;
        widget.clock.actions.left = "panel-toggle control-center calendar";
        widget.control-center.actions.left = "panel-toggle control-center home";
        widget.control-center.glyph = "home";
        widget.media.actions.left = "panel-toggle control-center media";
        widget.network.actions.left = "panel-toggle control-center network";
        widget.notifications.actions.left = "panel-toggle control-center notifications";
        widget.power_profile.actions.left = "panel-toggle control-center power";
        widget.sysmon.actions.left = "panel-toggle control-center system";
        widget.volume.actions.left = "panel-toggle control-center audio";
      };
    };
  };
}
