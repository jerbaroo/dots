{ lib, pkgs, ... }:
{
  options.desktop.tmux.start.command = lib.mkOption {
    default = "${pkgs.tmux}/bin/tmux new-session -A -s main";
    readOnly = true;
    type = lib.types.str;
  };
}
