{ config, lib, ... }:
{
  options.desktop.idle = {
    screenOffTimeout = lib.mkOption {
      default = config.desktop.lock.timeout + 60;
      defaultText = lib.literalExpression "config.desktop.lock.timeout + 60";
      description = "Idle time in seconds before turning off displays.";
      type = lib.types.ints.unsigned;
    };
    suspendTimeout = lib.mkOption {
      default = config.desktop.lock.timeout + (60 * 5);
      defaultText = lib.literalExpression "config.desktop.lock.timeout + (60 * 5)";
      description = "Idle time in seconds before suspending.";
      type = lib.types.ints.unsigned;
    };
  };
}
