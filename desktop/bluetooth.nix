# Define the desktop Bluetooth control command.
{ lib, pkgs, ... }:
{
  options.desktop.bluetooth = {
    guiCmd = lib.mkOption {
      default = lib.getExe' pkgs.blueman "blueman-manager";
      description = "Command to start the bluetooth GUI.";
      readOnly = true;
      type = lib.types.str;
    };
  };
}
