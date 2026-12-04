{ config, pkgs }:
let
  python = pkgs.python3.withPackages (ps: with ps; [ click ]);
in
pkgs.writeShellScriptBin "os" ''
  export OS_AUDIO_GUI_CMD="${config.desktop.audio.guiCmd}"
  export OS_BLUETOOTH_GUI_CMD="${config.desktop.bluetooth.guiCmd}"
  export OS_GRIM_PATH="${pkgs.grim}/bin/grim"
  export OS_NH_PATH="${pkgs.nh}/bin/nh"
  export OS_HOSTNAME="${config.desktop.hostname}"
  export OS_HYPRCTL_PATH="${config.desktop.hyprland.packages.hyprland}/bin/hyprctl"
  export OS_KANATA_CMD="${config.desktop.kanata.command}"
  export OS_USERNAME="${config.desktop.username}"
  export OS_SLURP_PATH="${pkgs.slurp}/bin/slurp"
  export OS_SWAPPY_PATH="${pkgs.swappy}/bin/swappy"
  exec ${python}/bin/python3 ${../os_cli.py} "$@"
''
