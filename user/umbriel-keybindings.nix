# Translate desktop shortcuts into Umbriel keybinds.
{
  config,
  lib,
  pkgs,
}:
let
  shell = config.desktop.shell;
  ghostty = lib.getExe config.programs.ghostty.package;
  command = {
    "audio-mute" = shell.volumeMute;
    "audio-settings" = config.desktop.audio.guiCmd;
    "bar" = shell.bar;
    "bluetooth-settings" = config.desktop.bluetooth.guiCmd;
    "brightness-down" = shell.brightnessDown;
    "brightness-up" = shell.brightnessUp;
    "browser" = config.desktop.browser.cmd;
    "clipboard" = shell.clipboard;
    "display-settings" = lib.getExe pkgs.wdisplays;
    "editor" = "${config.programs.doom-emacs.finalEmacsPackage}/bin/emacs";
    "file-manager" = lib.getExe config.programs.luciole.package;
    "launcher" = shell.launcher;
    "lock" = config.desktop.lock.cmd;
    "media-next" = shell.mediaNext;
    "media-previous" = shell.mediaPrevious;
    "media-toggle" = shell.mediaToggle;
    "music-player" = shell.music;
    "notifications" = shell.notifications;
    "password-manager" = lib.getExe pkgs.proton-pass;
    "screenshot" = shell.screenshot;
    "settings" = shell.settings;
    "system-monitor" = "${ghostty} -e ${config.desktop.btop.attach}";
    "terminal" = ghostty;
    "terminal-file-manager" = "${ghostty} -e ${lib.getExe pkgs.yazi}";
    "volume-down" = shell.volumeDown;
    "volume-up" = shell.volumeUp;
  };
  action = {
    "column-center" = "column-center";
    "column-move-left" = "column-move-left";
    "column-move-right" = "column-move-right";
    "column-promote" = "column-move-to-first";
    "consume-from-left" = "window-consume-from-left";
    "consume-from-right" = "window-consume-from-right";
    "consume-left" = "window-consume-left";
    "consume-or-expel-left" = "window-consume-or-expel-left";
    "consume-or-expel-right" = "window-consume-or-expel-right";
    "consume-right" = "window-consume-right";
    "floating" = "window-toggle-floating";
    "focus-down" = "window-focus-down";
    "focus-down-or-workspace" = "window-focus-or-workspace-down";
    "focus-left" = "window-focus-left";
    "focus-next" = "window-focus-next";
    "focus-previous" = "window-focus-last";
    "focus-right" = "window-focus-right";
    "focus-switch-floating" = "window-focus-switch-floating";
    "focus-up" = "window-focus-up";
    "focus-up-or-workspace" = "window-focus-or-workspace-up";
    "fullscreen" = "window-toggle-fullscreen";
    "height-decrease" = "window-modify-secondary-extent -0.02";
    "height-increase" = "window-modify-secondary-extent +0.02";
    "keybindings" = "cheatsheet-toggle";
    "maximize" = "window-toggle-maximize";
    "maximize-to-edges" = "window-toggle-maximize-to-edges";
    "overview" = "overview-toggle";
    "pin" = "window-toggle-pinned";
    "scratchpad-move" = "window-move-to-scratchpad main";
    "scratchpad-next" = "scratchpad-focus-next main";
    "scratchpad-restore" = "window-restore-from-scratchpad main";
    "scratchpad-toggle" = "scratchpad-toggle main";
    "session-quit" = "session-quit";
    "shortcuts-inhibit" = "shortcuts-inhibit-toggle";
    "tab-next" = "column-focus-tab-next";
    "tab-previous" = "column-focus-tab-previous";
    "tabs" = "column-toggle-tabbed";
    "width-cycle" = "window-cycle-primary-extent";
    "width-cycle-back" = "window-cycle-primary-extent-back";
    "width-decrease" = "window-modify-primary-extent -0.02";
    "width-increase" = "window-modify-primary-extent +0.02";
    "window-center" = "window-center";
    "window-close" = "window-close";
    "window-move-down" = "window-move-down";
    "window-move-up" = "window-move-up";
    "workspace-move-to-output-down" = "workspace-move-to-output-down";
    "workspace-move-to-output-left" = "workspace-move-to-output-left";
    "workspace-move-to-output-right" = "workspace-move-to-output-right";
    "workspace-move-to-output-up" = "workspace-move-to-output-up";
  };
  noRepeat = [
    "audio-mute"
    "floating"
    "focus-switch-floating"
    "fullscreen"
    "maximize"
    "maximize-to-edges"
    "media-toggle"
    "overview"
    "pin"
    "scratchpad-move"
    "scratchpad-restore"
    "shortcuts-inhibit"
    "tabs"
    "terminal"
    "window-close"
  ];
  allowWhenLocked = [
    "audio-mute"
    "brightness-down"
    "brightness-up"
    "media-next"
    "media-previous"
    "media-toggle"
    "volume-down"
    "volume-up"
  ];
  bindingAction =
    binding:
    if binding.action.type == "width-set" then
      "window-set-primary-extent ${toString binding.action.fraction}"
    else if binding.action ? workspace then
      {
        "workspace-switch" = "workspace-switch";
        "workspace-move-window" = "window-move-to-workspace";
      }
      .${binding.action.type}
      + " ${toString binding.action.workspace}"
    else if command ? ${binding.action.type} then
      "spawn ${command.${binding.action.type}}"
    else
      action.${binding.action.type};
  render =
    binding:
    let
      key = binding.key;
      value = bindingAction binding;
      properties =
        lib.optional (builtins.elem binding.action.type allowWhenLocked) "allow_when_locked = true"
        ++ lib.optional (binding.action.type == "shortcuts-inhibit") "allow_when_inhibited = true"
        ++ lib.optional (builtins.elem binding.action.type noRepeat) "repeat = false";
    in
    "${builtins.toJSON key} = "
    + (
      if properties == [ ] then
        builtins.toJSON value
      else
        "{ action = ${builtins.toJSON value}, ${lib.concatStringsSep ", " properties} }"
    );
in
lib.concatMapStringsSep "\n" render config.desktop.keybindings
