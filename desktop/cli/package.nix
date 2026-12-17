{
  config,
  lib,
  pkgs,
}:
let
  python = pkgs.python3.withPackages (ps: with ps; [ click ]);
  shell = builtins.removeAttrs config.desktop.shell [ "choice" ];
  shellCommands = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      name: command:
      "export OS_SHELL_${
        lib.toUpper (lib.replaceStrings [ "-" ] [ "_" ] name)
      }=${lib.escapeShellArg command}"
    ) shell
  );
in
pkgs.writeShellScriptBin "os" ''
  export OS_HOSTNAME=${lib.escapeShellArg config.desktop.hostname}
  export OS_NH_PATH=${lib.escapeShellArg (lib.getExe pkgs.nh)}
  export OS_SHELL_COMMANDS=${lib.escapeShellArg (lib.concatStringsSep " " (builtins.attrNames shell))}
  export OS_USERNAME=${lib.escapeShellArg config.desktop.username}
  ${shellCommands}
  exec ${python}/bin/python3 ${./os_cli.py} "$@"
''
