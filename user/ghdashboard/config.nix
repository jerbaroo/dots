{
  config,
  lib,
  pkgs,
  ...
}:
let
  ghdashboard = pkgs.callPackage ./package.nix {
    palette = lib.mapAttrs (_: colour: colour.hex) config.desktop.theme.palette;
  };
  ghdashboardWithParams = pkgs.writeShellScriptBin "ghdashboardwithparams" "${ghdashboard}/bin/ghdashboard ${toString config.desktop.ghdashboard.port} ${config.desktop.ghdashboard.readToken} $@";
in
{
  config = lib.mkIf config.desktop.ghdashboard.enable {
    home.packages = [ ghdashboardWithParams ];
    systemd.user.services.ghdashboard = lib.mkIf (config.desktop.ghdashboard.port != null) {
      Unit = {
        After = [ "graphical-session.target" ];
        BindsTo = [ "graphical-session.target" ];
        Description = "GitHub Dashboard";
      };
      Service = {
        ExecStart = "${ghdashboardWithParams}/bin/ghdashboardwithparams";
        Restart = "on-failure";
      };
      # Ready to run on graphical session start, but still needs to wait on
      # targets in "After".
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
