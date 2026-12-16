{
  config,
  pkgs,
  ...
}:
let
  onChange = pkgs.writeShellScript "monitor-on-change" ''
    ${config.desktop.cli.ui.reload}
  '';
in
{
  desktop.monitor.onChange = onChange;
}
