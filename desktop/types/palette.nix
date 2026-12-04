{ lib }:
let
  color = lib.types.submodule {
    options.hex = lib.mkOption {
      description = "RGB color in #RRGGBB hexadecimal notation.";
      type = lib.types.strMatching "#[0-9a-fA-F]{6}";
    };
  };
  roles = [
    "base"
    "blue"
    "crust"
    "flamingo"
    "green"
    "lavender"
    "mantle"
    "maroon"
    "mauve"
    "overlay0"
    "overlay1"
    "overlay2"
    "peach"
    "pink"
    "red"
    "rosewater"
    "sapphire"
    "sky"
    "subtext0"
    "subtext1"
    "surface0"
    "surface1"
    "surface2"
    "teal"
    "text"
    "yellow"
  ];
in
lib.types.submodule {
  options = lib.genAttrs roles (
    role:
    lib.mkOption {
      description = "Color for the ${role} palette role.";
      type = color;
    }
  );
}
