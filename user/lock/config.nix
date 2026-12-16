{
  config,
  lib,
  ...
}:
let
  # Swaylock expects RRGGBB colours without the palette's leading hash.
  colour = name: lib.removePrefix "#" config.desktop.theme.palette.${name}.hex;
  accent = colour config.desktop.theme.accent;
in
{
  config.desktop.lock.cmd = lib.mkDefault "${lib.getExe config.programs.noctalia.package} msg session lock";
  config.programs.swaylock = {
    enable = true;
    # Generate the configuration without installing swaylock.
    package = null;
    settings = {
      color = colour "crust";
      font = config.desktop.font.system.name;
      font-size = config.desktop.font.system.size;
      indicator-radius = 90;
      indicator-thickness = 8;
      show-failed-attempts = true;

      inside-color = colour "base";
      inside-clear-color = colour "base";
      inside-ver-color = colour "base";
      inside-wrong-color = colour "base";
      line-uses-inside = true;
      separator-color = colour "surface0";

      ring-color = colour "surface1";
      ring-clear-color = colour "yellow";
      ring-ver-color = accent;
      ring-wrong-color = colour "red";
      key-hl-color = accent;
      bs-hl-color = colour "red";

      text-color = colour "text";
      text-clear-color = colour "yellow";
      text-ver-color = colour "text";
      text-wrong-color = colour "red";
      caps-lock-key-hl-color = colour "peach";
      caps-lock-bs-hl-color = colour "red";
    };
  };
}
