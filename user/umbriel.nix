{
  config,
  lib,
  pkgs,
  ...
}:
let
  accent = config.desktop.theme.palette.${config.desktop.theme.accent}.hex;
  keybinds = import ./umbriel-keybindings.nix { inherit config lib pkgs; };
in
{
  home.packages = [ pkgs.umbriel ];
  xdg.configFile."umbriel/config.toml".text = ''
    [general]
    autostart = [${builtins.toJSON config.desktop.shell.start}, ${builtins.toJSON config.desktop.shell.setWallpaper}]

    [appearance.blur]
    enabled = ${builtins.toJSON config.desktop.appearance.blur.enabled}

    [colors]
    accent_primary = ${builtins.toJSON accent}

    [colors.border]
    focused = ${builtins.toJSON accent}

    [colors.overview]
    background_tint = ${builtins.toJSON "${config.desktop.theme.palette.${config.desktop.windowManagement.overview.background}.hex}FF"}

    [keybinds]
    ${keybinds}

    [[window_rule]]
    blur = ${builtins.toJSON config.desktop.appearance.blur.enabled}

    [[window_rule]]
    match.app_id = "^(com[.]mitchellh[.]ghostty|kitty)$"
    blur = ${builtins.toJSON config.desktop.appearance.blur.enabled}
    blur_ignore_alpha = 0.01

    [[layer_rule]]
    match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$"
    blur = ${builtins.toJSON config.desktop.appearance.blur.enabled}
    blur_optimized = false
  '';
}
