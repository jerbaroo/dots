# Define the desktop audio control command.
{ lib, pkgs, ... }:
{
  options.desktop.audio = {
    guiCmd = lib.mkOption {
      default = lib.getExe pkgs.pwvucontrol;
      description = "Command to start the audio GUI.";
      readOnly = true;
      type = lib.types.str;
    };
  };
}
