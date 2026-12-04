{ lib, ... }:
{
  options.desktop.spicetify.packages = lib.mkOption {
    description = "Spicetify packages";
    type = lib.types.attrs;
  };
}
