{ lib, ... }:
{
  # This indirection ensures we require the options used in config.nix.
  options.desktop.genericLinux = {
    enable = lib.mkOption {
      type = lib.types.bool;
    };
    nixGL.packages = lib.mkOption {
      type = lib.types.nullOr lib.types.attrs;
    };
  };
}
