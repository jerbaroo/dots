{ lib, ... }:
{
  options.desktop.windowManagement = {
    defaultColumnWidth = lib.mkOption {
      default = 0.333333;
      description = "Default width of scrolling layout columns as a fraction of available width.";
      type = lib.types.float;
    };
    float.center = lib.mkOption {
      default = false;
      description = "Float, center and resize apps launched through the floating-window helper.";
      type = lib.types.bool;
    };
    float.size.default = lib.mkOption {
      default = 0.85;
      description = "Height and width of floating windows as fractions of monitor dimensions (0 1].";
      type = lib.types.float;
    };
    layout = lib.mkOption {
      default = "scrolling";
      description = "Window layout type.";
      type = lib.types.enum [
        "dwindle"
        "scrolling"
      ];
    };
  };
}
