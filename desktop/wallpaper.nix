{ lib, ... }:
{
  options.desktop = {
    setWallpaperCmd = lib.mkOption {
      description = "Command to set the current wallpaper.";
      readOnly = true;
      type = lib.types.str;
    };
    wallpaper = lib.mkOption {
      description = "The wallpaper as a string.";
      readOnly = true;
      type = lib.types.str;
    };
    wallpaperBlurred = lib.mkOption {
      description = "A derivation that produces the blurred wallpaper.";
      readOnly = true;
      type = lib.types.package;
    };
    wallpaperName = lib.mkOption {
      description = "The filename of the wallpaper.";
      type = lib.types.str;
    };
  };
}
