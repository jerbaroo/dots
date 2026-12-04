{ config, lib, ... }:
{
  options.desktop.hyprland = {
    animationTime = lib.mkOption {
      default = { };
      description = ''
        Hyprland animation time in seconds, split by category so window motion
        and border effects pace independently. null disables all animations.
      '';
      type = lib.types.nullOr (
        lib.types.submodule {
          options = {
            border = lib.mkOption {
              default = 3 * config.desktop.hyprland.animationTime.window;
              description = "Time for the border colour and gradient-angle animations.";
              type = lib.types.addCheck lib.types.float (x: x > 0);
            };
            window = lib.mkOption {
              default = 0.3;
              description = "Time for window, layer, workspace and fade animations.";
              type = lib.types.addCheck lib.types.float (x: x > 0);
            };
          };
        }
      );
    };
    border.gradient = {
      angle = lib.mkOption {
        default = 45;
        description = "Angle of the active window border's gradient, in degrees.";
        type = lib.types.ints.unsigned;
      };
      animate = lib.mkOption {
        default = "none";
        description = ''
          Animate the active border's gradient angle: "none", "once" (a single
          sweep when a window gains focus, no idle cost), or "loop" (a constant
          spin, which forces a new frame every refresh — high GPU/battery cost).
        '';
        type = lib.types.enum [
          "none"
          "once"
          "loop"
        ];
      };
      colors = lib.mkOption {
        default = [ config.desktop.theme.accent ];
        description = ''
          Palette colour names forming the active border's gradient, in order.
          A single name gives a solid border.
        '';
        type = lib.types.listOf lib.types.str;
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
      iterations = lib.mkOption {
        default = 5;
        description = "Amount of regular (not liquid glass) blurring iterations.";
        type = lib.types.ints.unsigned;
      };
      size = lib.mkOption {
        default = 5;
        description = "Regular (not liquid glass) blur size.";
        type = lib.types.ints.unsigned;
      };
      threshold = lib.mkOption {
        default = 0.001;
        description = "Alpha below which blur is not applied.";
        type = lib.types.float;
      };
    };
    buttonRounding = lib.mkOption {
      default = config.desktop.hyprland.rounding / 2.0;
      defaultText = lib.literalExpression "config.desktop.hyprland.rounding / 2.0";
      description = "Corner radius of desktop buttons in pixels.";
      type = lib.types.addCheck lib.types.number (x: x >= 0);
    };
    defaultColumnWidth = lib.mkOption {
      default = 0.333333;
      description = "Default size of hyprland scrolling layout columns.";
      type = lib.types.float;
    };
    float.center = lib.mkOption {
      default = false;
      description = "Float, center and resize apps launched through the floatCenter helper.";
      type = lib.types.bool;
    };
    float.size.default = lib.mkOption {
      default = 0.85;
      description = "Height and width of floating windows (0 1].";
      type = lib.types.float;
    };
    gap = lib.mkOption {
      default = 8;
      description = "Gap between windows.";
      type = lib.types.ints.unsigned;
    };
    layout = lib.mkOption {
      default = "scrolling";
      description = "Hyprland layout type.";
      type = lib.types.enum [
        "dwindle"
        "scrolling"
      ];
    };
    packages = lib.mkOption {
      description = "Hyprland packages.";
      type = lib.types.attrs;
    };
    rounding = lib.mkOption {
      default = 12;
      description = "Rounding of borders.";
      type = lib.types.ints.unsigned;
    };
  };
}
