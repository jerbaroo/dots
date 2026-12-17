{ lib, pkgs, ... }:
{
  options.desktop.audio = {
    guiCmd = lib.mkOption {
      default = lib.getExe pkgs.pwvucontrol;
      description = "Command to start the audio GUI.";
      readOnly = true;
      type = lib.types.str;
    };
    guiTitle = lib.mkOption {
      default = "Volume Control";
      description = "Window title for the audio GUI.";
      readOnly = true;
      type = lib.types.str;
    };
  };
}
