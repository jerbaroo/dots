{
  lib,
  pkgs,
  ...
}:

{
  config = {
    desktop.audio = {
      guiCmd = lib.getExe pkgs.pwvucontrol;
      guiTitle = "Volume Control";
    };
    home.packages = [
      pkgs.dbus # TODO
      pkgs.gnugrep # TODO
      pkgs.playerctl
    ];
  };
}
