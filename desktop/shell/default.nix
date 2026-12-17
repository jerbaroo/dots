# Define desktop shell commands independently of their implementation.
{ lib, ... }:
let
  descriptions = {
    bar = "Toggle the desktop bar.";
    brightnessDown = "Decrease display brightness.";
    brightnessUp = "Increase display brightness.";
    clipboard = "Toggle the clipboard panel.";
    launcher = "Toggle the application launcher.";
    mediaNext = "Play the next media track.";
    mediaPrevious = "Play the previous media track.";
    mediaToggle = "Toggle media playback.";
    music = "Open the music player.";
    notifications = "Toggle the notifications panel.";
    reload = "Reload the desktop shell.";
    screenshot = "Capture a screen region.";
    setWallpaper = "Set the current wallpaper.";
    settings = "Toggle shell settings.";
    start = "Start the desktop shell.";
    volumeDown = "Decrease audio volume.";
    volumeMute = "Toggle audio mute.";
    volumeUp = "Increase audio volume.";
  };
in
{
  imports = [ ./noctalia.nix ];
  options.desktop.shell = {
    choice = lib.mkOption {
      default = "noctalia";
      description = "Desktop shell implementation to run.";
      type = lib.types.enum [ "noctalia" ];
    };
  }
  // lib.mapAttrs (
    _: description:
    lib.mkOption {
      inherit description;
      type = lib.types.str;
    }
  ) descriptions;
}
