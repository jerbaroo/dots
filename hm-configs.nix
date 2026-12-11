{ inputs }:
[
  rec {
    allowUnfreePredicate =
      pkg:
      builtins.elem (inputs.nixpkgs.lib.getName pkg) [
        "spotify"
      ];
    hostname = "ubuntu";
    username = "jeremy-barisch-rooney";

    homeConfig =
      {
        config,
        pkgs,
        ...
      }:
      {
        desktop = {
          inherit hostname username;
          appearance = {
            gap = 0;
            windowRounding = 0;
          };
          browser.homepage = "http://localhost:${toString config.desktop.ghdashboard.port}";
          font.code.size = 14;
          genericLinux = {
            enable = true;
            nixGL.packages = inputs.nixgl.packages;
          };
          lock.cmd = "swaylock";
          neo.colour = "gold";
          windowManagement.defaultColumnWidth = 0.5;
        };
        home.packages = [ pkgs.overskride ];
      };
  }
]
