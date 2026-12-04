{
  config,
  lib,
  ...
}:
let
  palettes = import ./palettes;
  paletteType = import ./types/palette.nix { inherit lib; };
  # OLED background overrides.
  oledOverrides = {
    base = {
      hex = "#000000";
    };
    mantle = {
      hex = "#010101";
    };
    crust = {
      hex = "#020202";
    };
  };
in
{
  options.desktop.theme = {
    accent = lib.mkOption {
      type = lib.types.str;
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
      type = paletteType;
    };
  };
}
