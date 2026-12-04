{ lib, ... }:
{
  options.desktop.lock = {
    cmd = lib.mkOption {
      description = "Command to lock the session.";
      type = lib.types.str;
    };
    timeout = lib.mkOption {
      default =
        let
          oneMinute = 60;
        in
        10 * oneMinute;
      description = "Time until system locks.";
      type = lib.types.ints.unsigned;
    };
  };
}
