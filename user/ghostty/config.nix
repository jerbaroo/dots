{
  config,
  ...
}:
{
  config.programs.ghostty = {
    enable = true;
    package = config.desktop.ghostty.package;
    settings = {
      background-opacity = config.desktop.appearance.backgroundOpacity;
      command = config.desktop.tmux.start.command;
      confirm-close-surface = false;
      font-family = config.desktop.font.code.name;
      font-size = config.desktop.font.code.size;
      scrollback-limit = 1000000000;
    };
  };
}
