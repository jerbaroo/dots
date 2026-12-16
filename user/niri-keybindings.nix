{
  config,
  lib,
  pkgs,
}:
let
  bind = keys: description: action: {
    inherit action description keys;
    args = { };
  };
  bindArg = keys: description: action: args: {
    inherit
      action
      args
      description
      keys
      ;
  };
  run =
    keys: description: command:
    bindArg keys description "spawn-sh" command;
  mod = "Super";
in
[
  (run "XF86MonBrightnessDown" "Decrease brightness" "${pkgs.brightnessctl}/bin/brightnessctl s 10%-")
  (run "XF86MonBrightnessUp" "Increase brightness" "${pkgs.brightnessctl}/bin/brightnessctl s +10%")
  (run "XF86AudioMute" "Toggle mute" "${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_SINK@ toggle")
  (run "XF86AudioLowerVolume" "Decrease volume"
    "${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_SINK@ 5%-"
  )
  (run "XF86AudioRaiseVolume" "Increase volume"
    "${pkgs.wireplumber}/bin/wpctl set-volume -l 1.0 @DEFAULT_SINK@ 5%+"
  )

  (run "${mod}+Ctrl+A" "Audio settings" config.desktop.audio.guiCmd)
  (run "${mod}+Ctrl+B" "Bluetooth settings" config.desktop.bluetooth.guiCmd)
  (run "${mod}+Shift+B" "Toggle bar" "${lib.getExe config.programs.noctalia.package} msg bar-toggle")
  (run "${mod}+C" "Toggle clipboard"
    "${lib.getExe config.programs.noctalia.package} msg panel-toggle clipboard"
  )
  (run "${mod}+D" "Yazi" "ghostty -e ${pkgs.yazi}/bin/yazi")
  (run "${mod}+Ctrl+D" "Display settings" "${pkgs.wdisplays}/bin/wdisplays")
  (run "${mod}+Shift+D" "Luciole" "${lib.getExe config.programs.luciole.package}")
  (run "${mod}+E" "Emacs" "${config.programs.doom-emacs.finalEmacsPackage}/bin/emacs")
  (bind "${mod}+F" "Toggle fullscreen" "fullscreen-window")
  (bind "${mod}+Shift+F" "Maximize column" "maximize-column")
  (run "${mod}+G" "Screenshot" "${lib.getExe config.programs.noctalia.package} msg screenshot-region")
  (run "${mod}+M" "Spotify" "spotify")
  (run "${mod}+N" "Toggle notifications"
    "${lib.getExe config.programs.noctalia.package} msg panel-toggle control-center notifications"
  )
  (bind "${mod}+O" "Toggle overview" "toggle-overview")
  (run "${mod}+P" "Proton Pass" "${lib.getExe pkgs.proton-pass}")
  (bind "${mod}+Q" "Close window" "close-window")
  (bind "${mod}+Shift+Q" "End session" "quit")
  (run "${mod}+S" "Settings" "${lib.getExe config.programs.noctalia.package} msg settings-toggle")
  (run "${mod}+T" "System monitor" "ghostty -e ${config.desktop.btop.attach}")
  (run "${mod}+W" "Browser" config.desktop.browser.cmd)
  (bind "${mod}+Equal" "Promote column" "move-column-to-first")

  (run "${mod}+Delete" "Lock session" config.desktop.lock.cmd)
  (run "${mod}+Return" "Terminal" "ghostty")
  (run "${mod}+Slash" "Toggle launcher"
    "${lib.getExe config.programs.noctalia.package} msg panel-toggle launcher"
  )
  (bind "${mod}+Shift+Slash" "Show keybindings" "show-hotkey-overlay")
  (bind "${mod}+Space" "Center visible columns" "center-visible-columns")
  (bind "${mod}+Shift+Space" "Toggle floating" "toggle-window-floating")
  (bind "${mod}+Tab" "Focus previous window" "focus-window-previous")

  (bind "${mod}+H" "Focus left" "focus-column-left")
  (bind "${mod}+J" "Focus down or next workspace" "focus-window-or-workspace-down")
  (bind "${mod}+K" "Focus up or previous workspace" "focus-window-or-workspace-up")
  (bind "${mod}+L" "Focus right" "focus-column-right")
  (bind "${mod}+WheelScrollUp" "Focus column left" "focus-column-left")
  (bind "${mod}+WheelScrollDown" "Focus column right" "focus-column-right")
]
++ (
  let
    workspace = n: [
      (bindArg "Super+${toString n}" "Focus workspace ${toString n}" "focus-workspace" n)
      (bindArg "Super+Shift+${toString n}" "Move window to workspace ${toString n}"
        "move-window-to-workspace"
        n
      )
    ];
  in
  lib.concatMap workspace (lib.range 1 9)
)
++ [
  (bind "Super+Shift+H" "Move window left" "consume-or-expel-window-left")
  (bind "Super+Shift+J" "Move window down" "move-window-down")
  (bind "Super+Shift+K" "Move window up" "move-window-up")
  (bind "Super+Shift+L" "Move window right" "consume-or-expel-window-right")
  (bind "Super+Comma" "Move column left" "move-column-left")
  (bind "Super+Period" "Move column right" "move-column-right")

  (bind "Super+Ctrl+H" "Move workspace to monitor left" "move-workspace-to-monitor-left")
  (bind "Super+Ctrl+J" "Move workspace to monitor down" "move-workspace-to-monitor-down")
  (bind "Super+Ctrl+K" "Move workspace to monitor up" "move-workspace-to-monitor-up")
  (bind "Super+Ctrl+L" "Move workspace to monitor right" "move-workspace-to-monitor-right")
]
++ (
  let
    widths = [
      {
        key = "1";
        percent = 10;
      }
      {
        key = "2";
        percent = 25;
      }
      {
        key = "3";
        percent = 33;
      }
      {
        key = "4";
        percent = 40;
      }
      {
        key = "5";
        percent = 50;
      }
      {
        key = "6";
        percent = 67;
      }
      {
        key = "7";
        percent = 75;
      }
      {
        key = "8";
        percent = 80;
      }
      {
        key = "9";
        percent = 90;
      }
      {
        key = "0";
        percent = 100;
      }
      {
        key = "Shift+3";
        percent = 30;
      }
      {
        key = "Shift+6";
        percent = 60;
      }
    ];
  in
  map (
    width:
    bindArg "Super+Alt+${width.key}" "Set column width to ${toString width.percent}%" "set-column-width"
      "${toString width.percent}%"
  ) widths
)
