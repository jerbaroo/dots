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
          inherit allowUnfreePredicate hostname username;
          browser.homepage = "http://localhost:${toString config.desktop.ghdashboard.port}";
          font.code.size = 14;
          genericLinux = {
            enable = true;
            nixGL.packages = inputs.nixgl.packages;
          };
          hyprland = {
            buttonRounding = 8; # TODO fix
            defaultColumnWidth = 0.5;
            gap = 0;
            rounding = 0;
          };
          lock.cmd = "swaylock";
          neo.colour = "gold";
        };
        home.packages = [ pkgs.overskride ];
      };
  }
]
