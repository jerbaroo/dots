{ lib, pkgs, ... }:
let
  openrgb = pkgs.openrgb;
in
{
  options.desktop.openrgb.command = lib.mkOption {
    default = "${openrgb}/bin/openrgb -c ff1300";
    description = "Command to set RGB colours";
    readOnly = true;
    type = lib.types.str;
  };
}
