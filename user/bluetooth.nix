{
  config,
  lib,
  pkgs,
  ...
}:
let
  package = pkgs.blueman;
in
{
  config = {
    desktop.bluetooth = {
      guiCmd = lib.getExe' package "blueman-manager";
      guiTitle = "Bluetooth Manager";
    };
    home.packages = [ package ];
  };
  options.desktop.bluetooth = {
    guiCmd = lib.mkOption {
      description = "Command to start the bluetooth GUI.";
      readOnly = true;
      type = lib.types.str;
    };
    guiTitle = lib.mkOption {
      description = "Window title for the bluetooth GUI.";
      readOnly = true;
      type = lib.types.str;
    };
  };
}
