# Configure personal Noctalia widget preferences.
{ config, ... }:
{
  programs.noctalia.settings.widget.workspaces = {
    active_pill_size = 1.0;
    empty_color = config.desktop.theme.palette.surface1.hex;
    focused_color = config.desktop.theme.palette.${config.desktop.theme.accent}.hex;
    inactive_pill_size = 1.0;
    occupied_color = config.desktop.theme.palette.overlay0.hex;
    style = "regular";
  };
}
