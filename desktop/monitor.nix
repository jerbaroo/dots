{ lib, ... }:
{
  options.desktop.monitor = {
    hdr.auto = lib.mkOption {
      default = true;
      description = "Enable auto HDR.";
      type = lib.types.bool;
    };
    onChange = lib.mkOption {
      description = "Command to run when connected monitors change.";
      readOnly = true;
      type = lib.types.package;
    };
    temperature = lib.mkOption {
      default = 5500;
      description = "Display color temperature in kelvin, or null to disable adjustment.";
      type = lib.types.nullOr (lib.types.ints.between 1000 10000);
    };
  };
}
