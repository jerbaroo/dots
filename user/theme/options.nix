{
  config,
  lib,
  ...
}:
let
  palettes = import ../palettes;
  # OLED overrides (mocha only).
  oledOverrides = {
    base = {
      hex = "#000000";
      rgb = {
        r = 0;
        g = 0;
        b = 0;
      };
      hsl = {
        h = 0;
        s = 0.0;
        l = 0.0;
      };
      oklch = {
        l = 0.0;
        c = 0.0;
        h = 0.0;
      };
    };
    mantle = {
      hex = "#010101";
      rgb = {
        r = 1;
        g = 1;
        b = 1;
      };
      hsl = {
        h = 0;
        s = 0.0;
        l = 0.00392156862745098;
      };
      oklch = {
        l = 0.06720461569746487;
        c = 0.0;
        h = 0.0;
      };
    };
    crust = {
      hex = "#020202";
      rgb = {
        r = 2;
        g = 2;
        b = 2;
      };
      hsl = {
        h = 0;
        s = 0.0;
        l = 0.00784313725490196;
      };
      oklch = {
        l = 0.0846725099673314;
        c = 0.0;
        h = 0.0;
      };
    };
  };
in
{
  options.desktop.theme = {
    accent = lib.mkOption {
      type = lib.types.str;
    };
    colorSchemes = lib.mkOption {
      description = "iTerm color schemes, for terminal themeing.";
      type = lib.types.attrs;
    };
    flavor = lib.mkOption {
      description = "Desktop color palette.";
      type = lib.types.enum (builtins.attrNames palettes);
    };
    oled = lib.mkOption {
      default = true;
      description = "Darken the palette's backgrounds for OLED panels.";
      type = lib.types.bool;
    };
    palette = lib.mkOption {
      default =
        let
          upstream = palettes.${config.desktop.theme.flavor};
        in
        if config.desktop.theme.oled then
          upstream // lib.mapAttrs (name: override: upstream.${name} // override) oledOverrides
        else
          upstream;
      description = "Colors from the selected desktop palette, including OLED overrides.";
      readOnly = true;
      type = lib.types.attrs;
    };
    paletteChanges = lib.mkOption {
      default =
        let
          upstream = palettes.mocha;
        in
        lib.filterAttrs (_: colour: colour.from != colour.to) (
          lib.mapAttrs (name: colour: {
            from = lib.toLower colour.hex;
            to = lib.toLower config.desktop.theme.palette.${name}.hex;
          }) upstream
        );
      description = "Calculated list of changes to apply to the palette";
      readOnly = true;
      type = lib.types.attrs;
    };
  };
}
