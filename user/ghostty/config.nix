{
  config,
  lib,
  ...
}:
let
  palette = config.desktop.theme.palette;
in
{
  config.programs.ghostty = {
    enable = true;
    package = config.desktop.ghostty.package;
    settings = {
      background = palette.base.hex;
      background-opacity = config.desktop.appearance.backgroundOpacity;
      command = config.desktop.tmux.start.command;
      confirm-close-surface = false;
      cursor-color = palette.rosewater.hex;
      cursor-text = palette.base.hex;
      font-family = config.desktop.font.code.name;
      font-size = config.desktop.font.code.size;
      foreground = palette.text.hex;
      palette = lib.imap0 (index: name: "${toString index}=${palette.${name}.hex}") [
        "surface1"
        "red"
        "green"
        "yellow"
        "blue"
        "pink"
        "teal"
        "subtext1"
        "surface2"
        "red"
        "green"
        "yellow"
        "blue"
        "pink"
        "teal"
        "subtext0"
      ];
      scrollback-limit = 1000000000;
      selection-background = palette.surface2.hex;
      selection-foreground = palette.base.hex;
      window-decoration = "none";
    };
  };
}
