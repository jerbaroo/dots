# High-level interface to Hyprglass.
{ lib, ... }:
{
  options.desktop.hyprland.blur.liquidGlass = {
    enabled = lib.mkOption {
      default = true;
      description = "Apply liquid glass effect for blurred windows.";
      type = lib.types.bool;
    };
    grain = lib.mkOption {
      default = 0.3;
      description = "Amount of frosted grain.";
      type = lib.types.addCheck lib.types.float (x: x >= 0 && x <= 1);
    };
    iterations = lib.mkOption {
      default = 3;
      description = "Amount of liquid glass blurring iterations.";
      type = lib.types.ints.unsigned;
    };
    size = lib.mkOption {
      default = 3.0;
      description = "Liquid glass blur size.";
      type = lib.types.float;
    };
  };
}
