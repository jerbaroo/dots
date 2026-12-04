{ pkgs, ... }:
{
  config = {
    home.packages = [ pkgs.blueman ];
    services.blueman-applet.enable = true;
  };
}
