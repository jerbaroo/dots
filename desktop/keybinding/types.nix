{ lib }:
let
  workspaceActions = [
    "workspace-move-window"
    "workspace-switch"
  ];
  actions = [
    "audio-mute"
    "audio-settings"
    "bar"
    "bluetooth-settings"
    "brightness-down"
    "brightness-up"
    "browser"
    "clipboard"
    "column-center"
    "column-move-left"
    "column-move-right"
    "column-promote"
    "consume-from-left"
    "consume-from-right"
    "consume-left"
    "consume-or-expel-left"
    "consume-or-expel-right"
    "consume-right"
    "display-settings"
    "editor"
    "file-manager"
    "floating"
    "focus-down"
    "focus-down-or-workspace"
    "focus-left"
    "focus-next"
    "focus-previous"
    "focus-right"
    "focus-switch-floating"
    "focus-up"
    "focus-up-or-workspace"
    "fullscreen"
    "height-decrease"
    "height-increase"
    "keybindings"
    "launcher"
    "lock"
    "maximize"
    "maximize-to-edges"
    "media-next"
    "media-previous"
    "media-toggle"
    "music-player"
    "notifications"
    "overview"
    "password-manager"
    "pin"
    "scratchpad-move"
    "scratchpad-next"
    "scratchpad-restore"
    "scratchpad-toggle"
    "screenshot"
    "session-quit"
    "settings"
    "shortcuts-inhibit"
    "system-monitor"
    "tab-next"
    "tab-previous"
    "tabs"
    "terminal"
    "terminal-file-manager"
    "volume-down"
    "volume-up"
    "width-cycle"
    "width-cycle-back"
    "width-decrease"
    "width-increase"
    "window-center"
    "window-close"
    "window-move-down"
    "window-move-up"
    "workspace-move-to-output-down"
    "workspace-move-to-output-left"
    "workspace-move-to-output-right"
    "workspace-move-to-output-up"
  ];
in
lib.types.either
  (lib.types.addCheck (lib.types.submodule {
    options.type = lib.mkOption {
      description = "Semantic desktop operation without arguments.";
      type = lib.types.enum actions;
    };
  }) (value: builtins.elem (value.type or null) actions))
  (
    lib.types.addCheck (lib.types.submodule {
      options = {
        type = lib.mkOption {
          description = "Semantic workspace operation.";
          type = lib.types.enum workspaceActions;
        };
        workspace = lib.mkOption {
          description = "Workspace number.";
          type = lib.types.ints.positive;
        };
      };
    }) (value: builtins.elem (value.type or null) workspaceActions)
  )
