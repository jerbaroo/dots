{
  config,
  lib,
  pkgs,
  ...
}:
let
  themeAccent =
    {
      peach = "orange";
      lavender = "purple";
      sapphire = "teal";
    }
    .${config.desktop.theme.accent} or config.desktop.theme.accent;
  themeName = "Colloid-${pkgs.lib.strings.toSentenceCase themeAccent}-Dark-Catppuccin";
  colloid = pkgs.colloid-gtk-theme.override {
    tweaks = [
      "black"
      "catppuccin"
      "normal"
      "float"
      "rimless"
    ];
    themeVariants = [ themeAccent ];
  };
  # Colloid's src/sass/_color-palette-catppuccin.scss mixes several flavors.
  # Map its actual source colors to desktop roles, not a single named palette.
  upstream = {
    base = [
      "#303446"
      "#1e1e2e"
    ];
    blue = [
      "#8caaee"
      "#1e66f5"
    ];
    crust = [
      "#232634"
      "#11111b"
    ];
    green = [
      "#a6d189"
      "#40a02b"
    ];
    mantle = [
      "#292c3c"
      "#24273a"
      "#181825"
    ];
    mauve = [
      "#ca9ee6"
      "#8839ef"
    ];
    overlay0 = [ "#9ca0b0" ];
    overlay1 = [ "#8c8fa1" ];
    overlay2 = [ "#7c7f93" ];
    peach = [
      "#ef9f76"
      "#fe640b"
    ];
    pink = [
      "#f4b8e4"
      "#ea76cb"
    ];
    red = [
      "#ea999c"
      "#e64553"
    ];
    sky = [
      "#04a5e5"
      "#99d1db"
    ];
    subtext0 = [ "#6c6f85" ];
    subtext1 = [ "#5c5f77" ];
    surface0 = [ "#ccd0da" ];
    surface1 = [ "#bcc0cc" ];
    surface2 = [ "#acb0be" ];
    teal = [
      "#81c8be"
      "#179299"
    ];
    text = [
      "#eff1f5"
      "#e6e9ef"
      "#dce0e8"
      "#4c4f69"
    ];
    yellow = [
      "#e5c890"
      "#df8e1d"
    ];
  };
  replacements = builtins.listToAttrs (
    lib.concatLists (
      lib.mapAttrsToList (
        role: colors:
        map (color: {
          name = color;
          value = config.desktop.theme.palette.${role}.hex;
        }) colors
      ) upstream
    )
  );
  # Recolor before Sass/asset generation, including derived colors. A single
  # substitution pass prevents target colors being replaced a second time.
  themePkg = colloid.overrideAttrs (old: {
    postPatch = (old.postPatch or "") + ''
      ${pkgs.python3}/bin/python3 - <<'PY'
      import json
      import re
      from pathlib import Path

      replacements = json.loads(${builtins.toJSON (builtins.toJSON replacements)})
      for filename in ["src/sass/_color-palette-catppuccin.scss", "assets.sh", "gtkrc.sh"]:
          path = Path(filename)
          source = path.read_text()
          # Colloid's legacy asset scripts use inconsistent orange/yellow
          # accents in their Catppuccin branches. Align them with the Sass palette.
          source = source.replace(
              "theme_color_dark='#fe640b'\n        theme_color_light='#fe8019'",
              "theme_color_dark='#fe640b'\n        theme_color_light='#ef9f76'",
          )
          source = source.replace(
              "theme_color_dark='#df8e1d'\n        theme_color_light='#ef9f76'",
              "theme_color_dark='#df8e1d'\n        theme_color_light='#e5c890'",
          )
          path.write_text(re.sub(
              r"#[0-9a-fA-F]{6}\b",
              lambda match: replacements.get(match[0].lower(), match[0]),
              source,
          ))
      PY
    '';
  });
in
{
  config = {
    home.pointerCursor = {
      enable = true;
      gtk.enable = true;
      name = "catppuccin-mocha-${config.desktop.theme.accent}-cursors";
      package =
        pkgs.catppuccin-cursors."mocha${pkgs.lib.strings.toSentenceCase config.desktop.theme.accent}";
      # x11.enable = true;
    };

    # GTK.
    gtk = {
      enable = true;
      # Icons.
      # ls /etc/profiles/per-user/jer/share/icons
      iconTheme = {
        name = "Papirus-Dark";
        package = pkgs.papirus-icon-theme;
      };
      gtk4.extraConfig = {
        gtk-application-prefer-dark-theme = 1;
      };
      # GTK Theme.
      # ls /etc/profiles/per-user/jer/share/themes
      theme = {
        name = themeName;
        package = themePkg;
      };
    };
    xdg.configFile = {
      "gtk-4.0/assets".source = "${themePkg}/share/themes/${themeName}/gtk-4.0/assets";
      "gtk-4.0/gtk.css".source = "${themePkg}/share/themes/${themeName}/gtk-4.0/gtk.css";
    };
  };
}
