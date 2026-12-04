{ config, pkgs, ... }:
{
  config = {
    # Required so fontconfig discovers fonts in ~/.nix-profile/share/fonts
    fonts.fontconfig.enable = true;
    gtk.font = {
      name = config.desktop.font.system.name;
      package = config.desktop.font.system.package;
      size = config.desktop.font.system.size;
    };
    home.packages = [
      config.desktop.font.code.package
      config.desktop.font.shell.package
      config.desktop.font.system.package
      pkgs.nerd-fonts.symbols-only
      pkgs.noto-fonts
    ];
  };
}
