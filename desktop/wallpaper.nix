{ config, lib, ... }:
let
  wallpaperPath = ./wallpapers/${config.desktop.wallpaperName};
in
{
  options.desktop = {
    wallpaper = lib.mkOption {
      default = "${wallpaperPath}";
      description = "The wallpaper as a string.";
      readOnly = true;
      type = lib.types.str;
    };
    wallpaperName = lib.mkOption {
      default = "pawel-czerwinski-4qHG5ewDRaU-unsplash.jpg";
      description = "The filename of the wallpaper.";
      type = lib.types.str;
    };
  };
}
