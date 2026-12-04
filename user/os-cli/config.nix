{ config, pkgs, ... }:
let
  cli = import ./package.nix { inherit config pkgs; };
in
{
  # Packages to be exported to ease development of the CLI outside Nix.
  config.home.packages = with pkgs; [
    cli
    grim
    nh
    slurp
    swappy
  ];
}
