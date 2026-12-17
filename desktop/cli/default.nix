{
  config,
  lib,
  pkgs,
  ...
}:
let
  cli = import ./package.nix { inherit config lib pkgs; };
in
{
  home.packages = [
    cli
    pkgs.nh
  ];
}
