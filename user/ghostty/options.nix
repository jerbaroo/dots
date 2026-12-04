{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.desktop.ghostty.package = lib.mkOption {
    default = config.lib.nixGL.wrap pkgs.ghostty;
    readOnly = true;
    type = lib.types.package;
  };
}
