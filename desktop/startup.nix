{ config, lib, ... }:
let
  # Use a list to preserve the startup order.
  commands = [
    {
      cmd = config.desktop.kanata.command;
      name = "kanata";
    }
    {
      cmd = config.desktop.btop.startDetached;
      name = "btop";
    }
  ];
  redirectLogs =
    name: cmd:
    "{ echo \"[$(date '+%Y-%m-%d %H:%M:%S')] Executing: ${name}\"; ${cmd}; } >> /tmp/${name}.log 2>&1";
in
{
  options.desktop.startup = {
    allCommands = lib.mkOption {
      default = map (app: redirectLogs app.name app.cmd) (
        commands ++ config.desktop.startup.extraCommands
      );
      description = "All commands to run after the graphical session target.";
      readOnly = true;
      type = lib.types.listOf lib.types.str;
    };
    extraCommands = lib.mkOption {
      default = [ ];
      description = "Extra commands to run after the graphical session target.";
      type = lib.types.listOf lib.types.attrs;
    };
  };
}
