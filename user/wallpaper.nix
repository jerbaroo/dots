{
  config,
  lib,
  pkgs,
  ...
}:
let
  wallpaperPath = ./wallpapers/${config.desktop.wallpaperName};
in
{
  desktop = {
    setWallpaperCmd = "${lib.getExe config.programs.noctalia.package} msg wallpaper-set ${lib.escapeShellArg config.desktop.wallpaper}";
    wallpaper = "${wallpaperPath}";
    wallpaperBlurred = pkgs.runCommand "blur-image" {
      nativeBuildInputs = [ pkgs.imagemagick ];
    } "magick ${wallpaperPath} -blur 20x20 $out";
    wallpaperName = lib.mkDefault "pawel-czerwinski-4qHG5ewDRaU-unsplash.jpg";
  };
}
