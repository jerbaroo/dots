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
    setWallpaperCmd = "${pkgs.awww}/bin/awww img ${wallpaperPath}";
    wallpaper = toString wallpaperPath;
    wallpaperBlurred = pkgs.runCommand "blur-image" {
      nativeBuildInputs = [ pkgs.imagemagick ];
    } "magick ${wallpaperPath} -blur 20x20 $out";
    wallpaperName = lib.mkDefault "pawel-czerwinski-4qHG5ewDRaU-unsplash.jpg";
  };
}
