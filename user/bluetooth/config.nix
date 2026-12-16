{ pkgs, ... }:
{
  config = {
    home.packages = [ pkgs.blueman ];
  };
}
