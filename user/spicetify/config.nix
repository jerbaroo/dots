{
  config,
  ...
}:
{
  config.programs.spicetify = {
    colorScheme = "mocha";
    enable = true;
    enabledExtensions = with config.desktop.spicetify.packages.extensions; [
      fullAppDisplay
      keyboardShortcut
    ];
    theme = config.desktop.spicetify.packages.themes.catppuccin;
    wayland = true;
  };
}
