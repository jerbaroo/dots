{
  config,
  lib,
  pkgs,
  system,
  ...
}:
let
  keybindings = import ../keybindings.nix {
    inherit
      config
      lib
      pkgs
      showKeybindings
      ;
  };
  keybindingsHelp =
    let
      width = lib.foldl' (width: row: lib.max width (builtins.stringLength row.keys)) 0 keybindings;
      format =
        row:
        row.keys
        + lib.concatStrings (lib.replicate (width - builtins.stringLength row.keys + 2) " ")
        + row.description;
    in
    pkgs.writeText "keybindings-help.txt" (
      "Keybindings\n\n" + lib.concatMapStringsSep "\n" format keybindings + "\n"
    );
  showKeybindings = pkgs.writeShellScript "show-keybindings" ''
    exec ${lib.getExe config.programs.foyer.package} text < ${keybindingsHelp}
  '';
  monitorListener = pkgs.writeShellScript "hyprland-monitor-listener" ''
    ${pkgs.socat}/bin/socat -U - UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock | while read -r line; do
      case "$line" in
        "monitoradded>>"*|"monitorremoved>>"*)
          echo "$line" >> /tmp/monitor-change
          ${config.desktop.monitor.onChange}
          ;;
      esac
    done
  '';
in
{
  config = {
    programs.foyer.keybindings = keybindings;
    assertions = [
      {
        assertion =
          config.desktop.appearance.border.gradient.animate != "none"
          -> builtins.length config.desktop.appearance.border.gradient.colors >= 2;
        message = "To animate border gradient at least two colours are needed.";
      }
    ];
    wayland.windowManager.hyprland = {
      configType = "lua";
      enable = true;
      package = config.desktop.hyprland.packages.hyprland;
      portalPackage = config.desktop.hyprland.packages.xdg-desktop-portal-hyprland;
      settings = {
        animation =
          let
            # Convert an animation to Hyprland syntax.
            animation = animationName: isBorderAnimation: curve: style: {
              _args = [
                (lib.generators.mkLuaInline (
                  let
                    styleStr = if style == null then "" else ", style=\"${style}\"";
                    field = if config.desktop.animation.curves.${curve}.type == "spring" then "spring" else "bezier";
                    seconds =
                      if isBorderAnimation then
                        config.desktop.appearance.animationTime.border
                      else
                        config.desktop.appearance.animationTime.window;
                  in
                  "{ leaf=\"${animationName}\", enabled=true, speed=${toString (seconds * 10)}, ${field}=\"${curve}\"${styleStr} }"
                ))
              ];
            };
            curveOf = name: config.desktop.animation.${name}.curve;
            gradient = config.desktop.appearance.border.gradient;
            # Styles of animation.
            drawer = "slidevert";
            pop = "popin 80%"; # Scaling in/out of place.
            slide = "slide"; # Lateral travel.
          in
          if config.desktop.appearance.animationTime == null then
            [ ]
          else
            [ (animation "border" true (curveOf "colorShift") null) ]
            ++ lib.optional (gradient.animate != "none") (
              animation "borderangle" true (
                if gradient.animate == "loop" then "linear" else "decelerate"
              ) gradient.animate
            )
            ++ [
              (animation "fade" false (curveOf "fadeIn") null)
              (animation "fadeIn" false (curveOf "fadeIn") null)
              (animation "fadeOut" false (curveOf "fadeOut") null)
              (animation "fadeLayersIn" false (curveOf "fadeIn") null)
              (animation "fadeLayersOut" false (curveOf "fadeOut") null)
              (animation "layersIn" false (curveOf "windowIn") pop)
              (animation "layersOut" false (curveOf "windowOut") pop)
              (animation "specialWorkspaceIn" false (curveOf "transitionY") drawer)
              (animation "specialWorkspaceOut" false (curveOf "windowOut") drawer)
              (animation "windowsIn" false (curveOf "windowIn") pop)
              (animation "windowsOut" false (curveOf "windowOut") pop)
              (animation "windowsMove" false (curveOf "windowMove") slide)
              # Keep both workspaces moving together throughout the transition.
              (animation "workspacesIn" false (curveOf "transitionY") drawer)
              (animation "workspacesOut" false (curveOf "transitionY") drawer)
            ];
        # Map each curve from 'animation.nix' to Hyprland syntax.
        curve =
          let
            toCurve = name: c: {
              _args = [
                name
                (lib.generators.mkLuaInline (
                  if c.type == "spring" then
                    "{ type=\"spring\", mass=${c.mass}, stiffness=${c.stiffness}, dampening=${c.dampening} }"
                  else
                    "{ type=\"bezier\", points={ { ${builtins.elemAt c.points 0}, ${builtins.elemAt c.points 1} }, { ${builtins.elemAt c.points 2}, ${builtins.elemAt c.points 3} } } }"
                ))
              ];
            };
          in
          lib.mapAttrsToList toCurve config.desktop.animation.curves;
        config = {
          # cursor.no_hardware_cursors = true;
          debug.disable_logs = false;
          decoration = {
            active_opacity = 1;
            blur = {
              enabled = config.desktop.appearance.blur.enabled;
              noise = 0.02;
              passes = config.desktop.appearance.blur.iterations;
              popups = true;
              size = config.desktop.appearance.blur.size;
            };
            inactive_opacity = 1;
            rounding = config.desktop.appearance.windowRounding;
          };
          dwindle.preserve_split = true;
          general = {
            border_size = config.desktop.appearance.border.size;
            "col.active_border" =
              let
                g = config.desktop.appearance.border.gradient;
                rgb = name: "\"rgb(${lib.strings.removePrefix "#" config.desktop.theme.palette.${name}.hex})\"";
              in
              lib.generators.mkLuaInline "{ colors = { ${lib.concatStringsSep ", " (map rgb g.colors)} }, angle = ${toString g.angle} }";
            "col.inactive_border" =
              "rgb(${pkgs.lib.strings.removePrefix "#" config.desktop.theme.palette.base.hex})";
            gaps_in = config.desktop.appearance.gap;
            gaps_out =
              let
                g = config.desktop.appearance.gap;
              in
              {
                top = 2 * g;
                right = g;
                bottom = 2 * g;
                left = g;
              };
            layout = config.desktop.windowManagement.layout;
            resize_on_border = true;
          };
          input.kb_options = "caps:swapescape";
          misc = {
            disable_hyprland_logo = true;
            vrr = 2;
          };
          render.cm_auto_hdr = config.desktop.monitor.hdr.auto;
          scrolling = {
            column_width = config.desktop.windowManagement.defaultColumnWidth;
            direction = "right";
            focus_fit_method = 1;
            fullscreen_on_one_column = false;
          };
          xwayland.force_zero_scaling = true;
        };
        monitor = [
          {
            output = "DP-1";
            bitdepth = 10;
          }
        ];
        env = map (tuple: { _args = tuple; }) [ ];
        # Hyprland hooks.
        on =
          let
            execOnStart = cmd: {
              _args = [
                "hyprland.start"
                (lib.generators.mkLuaInline ("function() hl.exec_cmd([[" + cmd + "]]) end"))
              ];
            };
          in
          map execOnStart (config.desktop.startup.allCommands ++ [ "${monitorListener}" ])
          ++ lib.optionals (config.desktop.windowManagement.layout == "scrolling") [
            {
              _args = [
                "window.open"
                (lib.generators.mkLuaInline ''
                  function(w)
                    if w.class == "kitty-below" then
                      local height = _G.kitty_below_height
                      _G.kitty_below_height = nil
                      hl.dispatch(hl.dsp.layout("consume_or_expel prev"))
                      if height then
                        hl.dispatch(hl.dsp.window.resize({
                          window = w,
                          x = w.size.x,
                          y = math.floor(height * 0.3),
                        }))
                      end
                    end
                  end
                '')
              ];
            }
          ];
        bind =
          let
            # Overview submaps handle vertical focus; lid suspend also works while locked.
            options = {
              "SUPER + J".submap_universal = false;
              "SUPER + K".submap_universal = false;
              "switch:on:Lid Switch".locked = true;
            };
          in
          map (
            binding:
            let
              inherit (binding) command keys description;
            in
            {
              _args = [
                keys
                (lib.generators.mkLuaInline command)
                (
                  {
                    inherit description;
                    submap_universal = true;
                  }
                  // (options.${keys} or { })
                )
              ];
            }
          ) keybindings;
        # Blur Quickshell components.
        layer_rule = [
          {
            blur = config.desktop.appearance.blur.enabled;
            # Necessary for how the Quickshell menu bar is built.
            ignore_alpha = config.desktop.appearance.blur.threshold;
            match.namespace = "^(${lib.concatStringsSep "|" (builtins.attrValues config.programs.foyer.layers)})$";
          }
          {
            # Fade the transient popups in/out in place.
            animation = "fade";
            match.namespace = "^(${
              lib.concatStringsSep "|" (
                with config.programs.foyer.layers;
                [
                  launcher
                  notifications
                  osd
                ]
              )
            })$";
          }
        ];
        window_rule =
          let
            floatRule = title: {
              center = true;
              float = true;
              match.title = "^(${title})$";
              size = "(monitor_w*${toString config.desktop.windowManagement.float.size.default}) (monitor_h*${toString config.desktop.windowManagement.float.size.default})";
            };
            noBorderIfSoleTile = {
              border_size = 0;
              match = {
                float = false;
                workspace = "f[1]";
              };
            };
            noBlur = {
              # Regular hyprland blur disabled if using hyprglass.
              no_blur = config.desktop.hyprland.blur.liquidGlass.enabled;
              match.title = "^(.*)$";
            };
          in
          map floatRule [
            config.desktop.audio.guiTitle
            config.desktop.bluetooth.guiTitle
            "wdisplays"
          ]
          ++ [
            noBorderIfSoleTile
            noBlur
            {
              # The portal picker has no app ID, so match its initial title.
              match.title = "^(Select what to share)$";
              float = true;
              center = true;
            }
            {
              match.class = "^kitty-below$";
              animation = "slide bottom";
            }
          ];
      };
    };
  };
}
