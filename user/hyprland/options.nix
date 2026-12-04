{ lib, ... }:
{
  options.desktop.hyprland.packages = lib.mkOption {
    description = "Hyprland packages.";
    type = lib.types.attrs;
  };
}
