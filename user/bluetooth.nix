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
    home.packages = [ package ];
    services.blueman-applet.enable = true;
  };
  options.desktop.bluetooth = {
    guiCmd = lib.mkOption {
      default = lib.getExe' package "blueman-manager";
      description = "Command to start the bluetooth GUI.";
      readOnly = true;
      type = lib.types.str;
    };
    guiTitle = lib.mkOption {
      default = "Bluetooth Manager";
      description = "Window title for the bluetooth GUI.";
      readOnly = true;
      type = lib.types.str;
    };
  };
}
