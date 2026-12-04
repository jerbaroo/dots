{ config, lib, ... }:
{
  options.desktop.neo.colour = lib.mkOption {
    default =
      {
        blue = "cyan";
        lavender = "pink";
        sapphire = "gold";
      }
      .${config.desktop.theme.accent} or config.desktop.theme.accent;
    description = "Color of neo";
    type = lib.types.str;
  };
}
