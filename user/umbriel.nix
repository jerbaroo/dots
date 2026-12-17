# Map desktop settings and keybindings to Umbriel.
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
  # Expose Umbriel's packaged units where Ubuntu's user systemd finds them.
  xdg.configFile."systemd/user/umbriel-session.target" = lib.mkIf config.desktop.genericLinux.enable {
    source = "${pkgs.umbriel}/share/systemd/user/umbriel-session.target";
  };
  xdg.configFile."systemd/user/umbriel-shutdown.target" =
    lib.mkIf config.desktop.genericLinux.enable
      {
        source = "${pkgs.umbriel}/share/systemd/user/umbriel-shutdown.target";
      };
  xdg.configFile."systemd/user/umbriel.service" = lib.mkIf config.desktop.genericLinux.enable {
    source = "${pkgs.umbriel}/share/systemd/user/umbriel.service";
  };
  xdg.configFile."umbriel/config.toml".text = ''
    [general]
    autostart = ${
      builtins.toJSON (
        [
          config.desktop.shell.start
          config.desktop.shell.setWallpaper
        ]
        ++ config.desktop.startup.allCommands
      )
    }

    [appearance]
    border_width = ${toString config.desktop.appearance.border.size}
    corner_radius = ${toString config.desktop.appearance.windowRounding}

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

    [layout]
    gap = ${toString config.desktop.appearance.gap}

    [layout.scrolling]
    default_extent_fraction = ${toString config.desktop.windowManagement.defaultColumnWidth}

    [output.DP-1]
    hdr = "auto"

    [[scratchpad]]
    name = "main"
    hide_when_empty = true
    layout.mode = "dwindle"

    [[window_rule]]
    blur = ${builtins.toJSON config.desktop.appearance.blur.enabled}
    default_floating_size = { width = ${toString config.desktop.windowManagement.float.size.default}, height = ${toString config.desktop.windowManagement.float.size.default} }

    [[window_rule]]
    match.app_id = "^(com[.]mitchellh[.]ghostty|kitty)$"
    blur = ${builtins.toJSON config.desktop.appearance.blur.enabled}
    blur_ignore_alpha = 0.01

    [[window_rule]]
    match.app_id = "^[Ss]potify$"
    default_scratchpad = "main"
    default_focused = true

    [[layer_rule]]
    match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$"
    blur = ${builtins.toJSON config.desktop.appearance.blur.enabled}
    blur_optimized = false
  '';
}
