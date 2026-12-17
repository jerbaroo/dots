{ lib, ... }:
{
  options.desktop.genericLinux = {
    enable = lib.mkOption {
      type = lib.types.bool;
    };
    nixGL.packages = lib.mkOption {
      type = lib.types.nullOr lib.types.attrs;
    };
  };
}
