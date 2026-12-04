{
  lib,
  pkgs,
  ...
}:
let
  iosevka-custom = pkgs.iosevka.override {
    # https://github.com/be5invis/Iosevka/blob/main/doc/custom-build.md
    privateBuildPlan = {
      family = "Iosevka Custom";
      ligations = {
        enables = [ "llggeq" ];
        inherits = "haskell";
      };
      serifs = "sans";
      slopes = {
        Italic = {
          angle = 9.4;
          css = "italic";
          menu = "italic";
          shape = "italic";
        };
        Upright = {
          angle = 0;
          css = "normal";
          menu = "upright";
          shape = "upright";
        };
      };
      spacing = "term";
      weights = {
        Bold = {
          css = 700;
          menu = 700;
          shape = 700;
        };
        Regular = {
          css = 400;
          menu = 400;
          shape = 400;
        };
      };
      widths.Normal = {
        css = "normal";
        menu = 5;
        shape = 500;
      };
    };
    set = "custom";
  };
in
{
  config = {
    desktop.font.code = {
      name = lib.mkDefault "Iosevka Custom";
      package = lib.mkDefault iosevka-custom;
    };
    home.packages = [
      pkgs.nerd-fonts.symbols-only
      pkgs.noto-fonts
    ];
  };
}
