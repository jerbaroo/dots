# Define shared desktop appearance preferences.
{ config, lib, ... }:
{
  options.desktop.appearance = {
    backgroundOpacity = lib.mkOption {
      default = 0.8;
      description = "Background opacity of coding environments.";
      type = lib.types.addCheck lib.types.float (x: x >= 0.0 && x <= 1.0) // {
        description = "Floating point number in [0 1].";
      };
    };
    border.size = lib.mkOption {
      default = 2;
      description = "Size of window borders.";
      type = lib.types.ints.unsigned;
    };
    blur = {
      enabled = lib.mkOption {
        default = true;
        description = "Enable background blur for transparent windows.";
        type = lib.types.bool;
      };
    };
    gap = lib.mkOption {
      default = 8;
      description = "Gap between windows.";
      type = lib.types.ints.unsigned;
    };
    rounding = lib.mkOption {
      default = 12;
      description = "Default corner radius for windows and the desktop shell in pixels.";
      type = lib.types.ints.unsigned;
    };
    shellPadding = lib.mkOption {
      default = 10;
      description = "Padding around desktop shell elements in pixels.";
      type = lib.types.ints.unsigned;
    };
    shellRounding = lib.mkOption {
      default = config.desktop.appearance.rounding;
      defaultText = lib.literalExpression "config.desktop.appearance.rounding";
      description = "Corner radius for the desktop shell in pixels.";
      type = lib.types.ints.unsigned;
    };
    shellSpacing = lib.mkOption {
      default = 10;
      description = "Spacing between desktop shell elements in pixels.";
      type = lib.types.ints.unsigned;
    };
    windowRounding = lib.mkOption {
      default = config.desktop.appearance.rounding;
      defaultText = lib.literalExpression "config.desktop.appearance.rounding";
      description = "Corner radius for windows in pixels.";
      type = lib.types.ints.unsigned;
    };
  };
}
