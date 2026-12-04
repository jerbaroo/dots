{
  config,
  lib,
  pkgs,
  showKeybindings,
}:
let
  dispatch = action: arg: hl "dsp.${action}" arg;
  dispatchFocusMoveInDirection = direction: ''
    function()
      local window = hl.get_active_window()
      local workspace = hl.get_active_workspace()
      -- Disable built-in fallbacks only for this synchronous focus attempt.
      local focusOptions = {
        ["binds.movefocus_cycles_fullscreen"] = false,
        ["binds.window_direction_monitor_fallback"] = false,
        ["general.no_focus_fallback"] = true,
      }
      local previousOptions = {}
      for name, value in pairs(focusOptions) do
        previousOptions[name] = hl.get_config(name)
      end
      hl.config(focusOptions)
      local result = hl.dispatch(hl.dsp.focus({ direction = "${direction}" }))
      hl.config(previousOptions)
      if not result.ok and result.code ~= "not_found" then
        return result
      end
      if hl.get_active_window() ~= window then
        return
      end
      local id = workspace and workspace.id
      if not id or id < 1 or id > 9 then
        return
      end
      local target = id ${if direction == "d" then "+ 1" else "- 1"}
      if target >= 1 and target <= 9 then
        return hl.dispatch(hl.dsp.focus({ workspace = target }))
      end
    end
  '';
  dispatchFocusMoveToWorkspace = workspace: dispatch "focus" "{ workspace = \"${workspace}\" }";
  dispatchLayoutSwapCol = direction: dispatch "layout" "\"swapcol ${direction}\"";
  dispatchWindowMoveInDirection =
    direction: dispatch "window.move" "{ direction = \"${direction}\" }";
  dispatchWindowMoveToWorkspace =
    workspace: dispatch "window.move" "{ workspace = \"${workspace}\" }";
  dispatchWorkspaceMoveInDirection =
    direction: dispatch "workspace.move" "{ monitor = \"${direction}\" }";
  execCmd = cmd: "hl.dsp.exec_cmd(\"${cmd}\")";
  floatCenter =
    cmd:
    lib.optionalString config.desktop.windowManagement.float.center "[float;center;${floatSize config.desktop.windowManagement.float.size.default}] "
    + cmd;
  floatSize = fraction: "size (monitor_w*${toString fraction}) (monitor_h*${toString fraction})";
  hl = action: arg: "hl.${action}(${arg})";
  mod = "SUPER";
  zoomFactor = 0.2;
in
[
  # Function keys
  {
    keys = "XF86MonBrightnessDown";
    description = "Decrease brightness";
    command = execCmd "${pkgs.brightnessctl}/bin/brightnessctl s 10%-";
  }
  {
    keys = "XF86MonBrightnessUp";
    description = "Increase brightness";
    command = execCmd "${pkgs.brightnessctl}/bin/brightnessctl s +10%";
  }
  {
    keys = "XF86AudioMute";
    description = "Toggle mute";
    command = execCmd "${pkgs.wireplumber}/bin/wpctl set-mute @DEFAULT_SINK@ toggle";
  }
  {
    keys = "XF86AudioLowerVolume";
    description = "Decrease volume";
    command = execCmd "${pkgs.wireplumber}/bin/wpctl set-volume @DEFAULT_SINK@ 5%-";
  }
  {
    keys = "XF86AudioRaiseVolume";
    description = "Increase volume";
    command = execCmd "${pkgs.wireplumber}/bin/wpctl set-volume -l 1.0 @DEFAULT_SINK@ 5%+";
  }

  # Alphabet keys.
  {
    keys = "${mod} + CTRL + A";
    description = "Audio settings";
    command = execCmd (floatCenter config.desktop.audio.guiCmd);
  }
  {
    keys = "${mod} + CTRL + B";
    description = "Bluetooth settings";
    command = execCmd (floatCenter config.desktop.bluetooth.guiCmd);
  }
  {
    keys = "${mod} + SHIFT + B";
    description = "Toggle bar";
    command = execCmd "${lib.getExe config.programs.foyer.package} bar toggle";
  }
  {
    keys = "${mod} + C";
    description = "Center column";
    command = dispatch "layout" "\"center\"";
  }
  {
    keys = "${mod} + D";
    description = "Yazi";
    command = execCmd "kitty ${pkgs.yazi}/bin/yazi";
  }
  {
    keys = "${mod} + CTRL + D";
    description = "Display settings";
    command = execCmd "${pkgs.wdisplays}/bin/wdisplays";
  }
  {
    keys = "${mod} + SHIFT + D";
    description = "Nautilus";
    command = execCmd "${pkgs.nautilus}/bin/nautilus";
  }
  {
    keys = "${mod} + E";
    description = "Emacs";
    command = execCmd "${config.programs.doom-emacs.finalEmacsPackage}/bin/emacs";
  }
  {
    keys = "${mod} + F";
    description = "Toggle fullscreen";
    command = dispatch "window.fullscreen" "{ mode = \"fullscreen\" }";
  }
  # https://wiki.hypr.land/Configuring/Basics/Dispatchers/#fullscreenstate
  {
    keys = "${mod} + SHIFT + F";
    description = "Toggle client fullscreen";
    command = dispatch "window.fullscreen_state" "{ client = 2, internal = 0 }";
  }
  {
    keys = "${mod} + G";
    description = "Screenshot";
    command = execCmd config.desktop.cli.screenshot;
  }
  {
    keys = "${mod} + M";
    description = "Spotify";
    command = execCmd "spotify";
  }
  {
    keys = "${mod} + N";
    description = "Toggle notifications";
    command = execCmd "${lib.getExe config.programs.foyer.package} notifications toggle";
  }
  {
    keys = "${mod} + O";
    description = "Toggle overview";
    command = ''function() hl.plugin.scrolloverview.overview("toggle all") end'';
  }
  {
    keys = "${mod} + R";
    description = "Pick color";
    command = execCmd "${pkgs.hyprpicker}/bin/hyprpicker --autocopy";
  }
  {
    keys = "${mod} + SHIFT + R";
    description = "Pick color including inactive windows";
    command = execCmd "${pkgs.hyprpicker}/bin/hyprpicker --autocopy --render-inactive";
  }
  {
    keys = "${mod} + P";
    description = "Proton Pass";
    command = execCmd "${lib.getExe pkgs.proton-pass}";
  }
  {
    keys = "${mod} + Q";
    description = "Close window";
    command = dispatch "window.close" "";
  }
  {
    keys = "${mod} + SHIFT + Q";
    description = "End session";
    command = execCmd "${pkgs.hyprshutdown}/bin/hyprshutdown";
  }
  {
    keys = "${mod} + S";
    description = "Settings";
    command = execCmd "${lib.getExe config.programs.foyer.package} settings";
  }
  {
    keys = "${mod} + T";
    description = "System monitor";
    command = execCmd (floatCenter "kitty ${config.desktop.btop.attach}");
  }
  {
    keys = "${mod} + W";
    description = "Browser";
    command = execCmd config.desktop.browser.cmd;
  }
  {
    keys = "${mod} + equal";
    description = "Promote column";
    command = dispatch "layout" "\"promote\"";
  }

  # Other keys
  {
    keys = "${mod} + DELETE";
    description = "Lock session";
    command = execCmd config.desktop.lock.cmd;
  }
  {
    keys = "${mod} + RETURN";
    description = "Terminal";
    command = execCmd "kitty";
  }
  {
    keys = "${mod} + SHIFT + RETURN";
    description = "Terminal below active window";
    command = ''
      function()
        local w = hl.get_active_window()
        _G.kitty_below_height = w and w.size.y or nil
        hl.exec_cmd("kitty --class kitty-below")
      end
    '';
  }
  {
    keys = "${mod} + SLASH";
    description = "Toggle launcher";
    command = execCmd "${lib.getExe config.programs.foyer.package} launcher toggle";
  }
  {
    keys = "${mod} + SHIFT + SLASH";
    description = "Show keybindings";
    command = execCmd showKeybindings;
  }
  {
    keys = "${mod} + SPACE";
    description = "Fit visible columns or toggle split";
    command =
      if config.desktop.windowManagement.layout == "dwindle" then
        dispatch "togglesplit" ""
      else
        dispatch "layout" "\"fit visible\"";
  }
  {
    keys = "${mod} + SHIFT + SPACE";
    description = "Toggle floating";
    command = dispatch "window.float" "";
  }
  {
    keys = "${mod} + TAB";
    description = "Focus previous window";
    command = ''
      function()
        local window = hl.get_last_window()
        if window then
          return hl.dispatch(hl.dsp.focus({ window = window }))
        end
      end
    '';
  }
  {
    keys = "${mod} + SHIFT + TAB";
    description = "Cycle windows";
    command = dispatch "window.cycle_next" "";
  }

  ##### Focus #####

  # Move focus in direction.
  {
    keys = "${mod} + H";
    description = "Focus left";
    command = dispatch "layout" "\"focus l\"";
  }
  {
    keys = "${mod} + J";
    description = "Focus down or next workspace (1-9)";
    command = dispatchFocusMoveInDirection "d";
  }
  {
    keys = "${mod} + K";
    description = "Focus up or previous workspace (1-9)";
    command = dispatchFocusMoveInDirection "u";
  }
  {
    keys = "${mod} + L";
    description = "Focus right";
    command = dispatch "layout" "\"focus r\"";
  }

  # Navigate columns with the mouse wheel.
  {
    keys = "${mod} + mouse_up";
    description = "Focus column left";
    command = dispatch "layout" "\"focus l\"";
  }
  {
    keys = "${mod} + mouse_down";
    description = "Focus column right";
    command = dispatch "layout" "\"focus r\"";
  }

  # Move focus to workspace.
  {
    keys = "${mod} + 0";
    description = "Focus workspace 0";
    command = dispatchFocusMoveToWorkspace "0";
  }
  {
    keys = "${mod} + 1";
    description = "Focus workspace 1";
    command = dispatchFocusMoveToWorkspace "1";
  }
  {
    keys = "${mod} + 2";
    description = "Focus workspace 2";
    command = dispatchFocusMoveToWorkspace "2";
  }
  {
    keys = "${mod} + 3";
    description = "Focus workspace 3";
    command = dispatchFocusMoveToWorkspace "3";
  }
  {
    keys = "${mod} + 4";
    description = "Focus workspace 4";
    command = dispatchFocusMoveToWorkspace "4";
  }
  {
    keys = "${mod} + 5";
    description = "Focus workspace 5";
    command = dispatchFocusMoveToWorkspace "5";
  }
  {
    keys = "${mod} + 6";
    description = "Focus workspace 6";
    command = dispatchFocusMoveToWorkspace "6";
  }
  {
    keys = "${mod} + 7";
    description = "Focus workspace 7";
    command = dispatchFocusMoveToWorkspace "7";
  }
  {
    keys = "${mod} + 8";
    description = "Focus workspace 8";
    command = dispatchFocusMoveToWorkspace "8";
  }
  {
    keys = "${mod} + 9";
    description = "Focus workspace 9";
    command = dispatchFocusMoveToWorkspace "9";
  }

  ##### Windows #####

  # Move window in direction.
  {
    keys = "${mod} + SHIFT + H";
    description = "Move window left";
    command = dispatchWindowMoveInDirection "l";
  }
  {
    keys = "${mod} + SHIFT + J";
    description = "Move window down";
    command = dispatchWindowMoveInDirection "d";
  }
  {
    keys = "${mod} + SHIFT + K";
    description = "Move window up";
    command = dispatchWindowMoveInDirection "u";
  }
  {
    keys = "${mod} + SHIFT + L";
    description = "Move window right";
    command = dispatchWindowMoveInDirection "r";
  }

  # Move window to workspace.
  {
    keys = "${mod} + SHIFT + 0";
    description = "Move window to workspace 0";
    command = dispatchWindowMoveToWorkspace "0";
  }
  {
    keys = "${mod} + SHIFT + 1";
    description = "Move window to workspace 1";
    command = dispatchWindowMoveToWorkspace "1";
  }
  {
    keys = "${mod} + SHIFT + 2";
    description = "Move window to workspace 2";
    command = dispatchWindowMoveToWorkspace "2";
  }
  {
    keys = "${mod} + SHIFT + 3";
    description = "Move window to workspace 3";
    command = dispatchWindowMoveToWorkspace "3";
  }
  {
    keys = "${mod} + SHIFT + 4";
    description = "Move window to workspace 4";
    command = dispatchWindowMoveToWorkspace "4";
  }
  {
    keys = "${mod} + SHIFT + 5";
    description = "Move window to workspace 5";
    command = dispatchWindowMoveToWorkspace "5";
  }
  {
    keys = "${mod} + SHIFT + 6";
    description = "Move window to workspace 6";
    command = dispatchWindowMoveToWorkspace "6";
  }
  {
    keys = "${mod} + SHIFT + 7";
    description = "Move window to workspace 7";
    command = dispatchWindowMoveToWorkspace "7";
  }
  {
    keys = "${mod} + SHIFT + 8";
    description = "Move window to workspace 8";
    command = dispatchWindowMoveToWorkspace "8";
  }
  {
    keys = "${mod} + SHIFT + 9";
    description = "Move window to workspace 9";
    command = dispatchWindowMoveToWorkspace "9";
  }

  # Move column horizontally in scrolling mode.
  {
    keys = "${mod} + COMMA";
    description = "Move column left";
    command = dispatchLayoutSwapCol "l";
  }
  {
    keys = "${mod} + PERIOD";
    description = "Move column right";
    command = dispatchLayoutSwapCol "r";
  }

  ##### Workspaces #####

  # Move workspace in direction.
  {
    keys = "${mod} + CTRL + H";
    description = "Move workspace to monitor left";
    command = dispatchWorkspaceMoveInDirection "l";
  }
  {
    keys = "${mod} + CTRL + J";
    description = "Move workspace to monitor down";
    command = dispatchWorkspaceMoveInDirection "d";
  }
  {
    keys = "${mod} + CTRL + K";
    description = "Move workspace to monitor up";
    command = dispatchWorkspaceMoveInDirection "u";
  }
  {
    keys = "${mod} + CTRL + L";
    description = "Move workspace to monitor right";
    command = dispatchWorkspaceMoveInDirection "r";
  }

  ##### Resizing and zooming #####

  # Resize column width
  {
    keys = "${mod} +         ALT + 1";
    description = "Set column width to 10%";
    command = dispatch "layout" "\"colresize 0.1\"";
  }
  {
    keys = "${mod} +         ALT + 2";
    description = "Set column width to 25%";
    command = dispatch "layout" "\"colresize 0.25\"";
  }
  {
    keys = "${mod} +         ALT + 3";
    description = "Set column width to 33%";
    command = dispatch "layout" "\"colresize 0.333333\"";
  }
  {
    keys = "${mod} + SHIFT + ALT + 3";
    description = "Set column width to 30%";
    command = dispatch "layout" "\"colresize 0.3\"";
  }
  {
    keys = "${mod} +         ALT + 4";
    description = "Set column width to 40%";
    command = dispatch "layout" "\"colresize 0.4\"";
  }
  {
    keys = "${mod} +         ALT + 5";
    description = "Set column width to 50%";
    command = dispatch "layout" "\"colresize 0.5\"";
  }
  {
    keys = "${mod} +         ALT + 6";
    description = "Set column width to 67%";
    command = dispatch "layout" "\"colresize 0.666666\"";
  }
  {
    keys = "${mod} + SHIFT + ALT + 6";
    description = "Set column width to 60%";
    command = dispatch "layout" "\"colresize 0.6\"";
  }
  {
    keys = "${mod} +         ALT + 7";
    description = "Set column width to 75%";
    command = dispatch "layout" "\"colresize 0.75\"";
  }
  {
    keys = "${mod} +         ALT + 8";
    description = "Set column width to 80%";
    command = dispatch "layout" "\"colresize 0.8\"";
  }
  {
    keys = "${mod} +         ALT + 9";
    description = "Set column width to 90%";
    command = dispatch "layout" "\"colresize 0.9\"";
  }
  {
    keys = "${mod} +         ALT + 0";
    description = "Set column width to 100%";
    command = dispatch "layout" "\"colresize 1.0\"";
  }

  # Zoom
  {
    keys = "${mod} + SHIFT + U";
    description = "Zoom out";
    command = execCmd "hyprctl keyword cursor:zoom_factor $(hyprctl -j getoption cursor:zoom_factor | ${pkgs.jq}/bin/jq '[.float - ${toString zoomFactor}, 1.0] | max')";
  }
  {
    keys = "${mod} + SHIFT + I";
    description = "Zoom in";
    command = execCmd "hyprctl keyword cursor:zoom_factor $(hyprctl -j getoption cursor:zoom_factor | ${pkgs.jq}/bin/jq '.float + ${toString zoomFactor}')";
  }
  {
    keys = "${mod} + SHIFT + O";
    description = "Reset zoom";
    command = execCmd "hyprctl keyword cursor:zoom_factor 1";
  }

  {
    keys = "switch:on:Lid Switch";
    description = "Suspend on lid close";
    command = execCmd "systemctl suspend";
  }
]
