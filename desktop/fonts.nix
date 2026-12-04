{
  config,
  lib,
  pkgs,
  ...
}:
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
    ];
  };
  options.desktop = {
    font = {
      code = {
        name = lib.mkOption {
          description = "Name of font for coding environments.";
          type = lib.types.str;
        };
        package = lib.mkOption {
          description = "Package providing the coding-environment font.";
          type = lib.types.package;
        };
        size = lib.mkOption {
          default = 18;
          description = "Size of font for coding environments.";
          type = lib.types.ints.unsigned;
        };
      };
      shell = {
        name = lib.mkOption {
          default = "Cascadia Mono";
          description = "Name of desktop shell font.";
          type = lib.types.str;
        };
        package = lib.mkOption {
          default = pkgs.cascadia-code;
          description = "Package providing the desktop shell font.";
          type = lib.types.package;
        };
        size = lib.mkOption {
          default = 18;
          description = "Size of desktop shell font.";
          type = lib.types.ints.unsigned;
        };
      };
      system = {
        name = lib.mkOption {
          default = "Atkinson Hyperlegible";
          description = "Name of system font.";
          type = lib.types.str;
        };
        package = lib.mkOption {
          default = pkgs.atkinson-hyperlegible;
          description = "Package providing the system font.";
          type = lib.types.package;
        };
        size = lib.mkOption {
          default = 18;
          description = "Size of system font.";
          type = lib.types.ints.unsigned;
        };
      };
    };
  };
}
