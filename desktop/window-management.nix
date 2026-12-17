{ lib, ... }:
{
  options.desktop.windowManagement = {
    defaultColumnWidth = lib.mkOption {
      default = 0.5;
      description = "Default width of scrolling layout columns as a fraction of available width.";
      type = lib.types.float;
    };
    float.size.default = lib.mkOption {
      default = 0.85;
      description = "Height and width of floating windows as fractions of monitor dimensions (0 1].";
      type = lib.types.float;
    };
    overview.background = lib.mkOption {
      default = "base";
      description = "Palette role for the overview background.";
      type = lib.types.enum (
        builtins.attrNames ((import ./palette/types.nix { inherit lib; }).getSubOptions [ ])
      );
    };
  };
}
