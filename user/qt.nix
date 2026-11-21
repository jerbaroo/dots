{ pkgs, ... }:
{
  home.packages = with pkgs.kdePackages; [
    ark
    filelight
    okular
  ];
  qt.enable = true;
}
