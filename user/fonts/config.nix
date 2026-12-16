{
  lib,
  pkgs,
  ...
}:
{
  config = {
    desktop.font.code = {
      name = lib.mkDefault "JetBrains Mono";
      package = lib.mkDefault pkgs.jetbrains-mono;
    };
    home.packages = [
      pkgs.nerd-fonts.symbols-only
      pkgs.noto-fonts
    ];
  };
}
