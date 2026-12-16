{
  config,
  lib,
  pkgs,
  ...
}:
let
  palette = config.desktop.theme.palette;
  accent = palette.${config.desktop.theme.accent}.hex;
  keys = import ./niri-keybindings.nix { inherit config lib pkgs; };
  floatRule = title: {
    default-column-width.proportion = config.desktop.windowManagement.float.size.default;
    default-window-height.proportion = config.desktop.windowManagement.float.size.default;
    match._props.title = "^(${title})$";
    open-floating = true;
  };
in
{
  wayland.windowManager.niri = {
    enable = true;
    settings = {
      _children = [
        {
          output = {
            _args = [ "DP-1" ];
            scale = 1;
          };
        }
      ]
      ++ map (rule: { window-rule = rule; }) (
        map floatRule [
          config.desktop.audio.guiTitle
          config.desktop.bluetooth.guiTitle
          "wdisplays"
        ]
        ++ [
          {
            draw-border-with-background = false;
          }
          {
            background-effect.blur = config.desktop.appearance.blur.enabled;
            match._props.app-id = "^(kitty|com\\.mitchellh\\.ghostty)$";
          }
          {
            match._props.title = "^(Select what to share)$";
            open-floating = true;
          }
        ]
      )
      ++ map (command: { spawn-sh-at-startup = command; }) config.desktop.startup.allCommands
      ++ [
        { spawn-at-startup = lib.getExe config.programs.noctalia.package; }
        {
          spawn-at-startup._args = [
            "${pkgs.swaybg}/bin/swaybg"
            "-i"
            config.desktop.wallpaper
            "-m"
            "fill"
          ];
        }
      ];
      binds = lib.listToAttrs (
        map (binding: {
          name = binding.keys;
          value = {
            _props.hotkey-overlay-title = binding.description;
            "${binding.action}" = binding.args;
          };
        }) keys
      );
      input.keyboard.xkb.options = "caps:swapescape";
      layout = {
        always-center-single-column = true;
        border = {
          active-color = accent;
          inactive-color = palette.base.hex;
          width = config.desktop.appearance.border.size;
        };
        center-focused-column = "always";
        default-column-width.proportion = config.desktop.windowManagement.defaultColumnWidth;
        focus-ring.off = { };
        gaps = config.desktop.appearance.gap;
        struts =
          let
            gap = config.desktop.appearance.gap;
          in
          {
            bottom = gap;
            left = 0;
            right = 0;
            top = gap;
          };
      };
      recent-windows.binds."Super+Shift+Tab".previous-window = { };
      switch-events.lid-close.spawn = [
        "systemctl"
        "suspend"
      ];
    };
  };
}
