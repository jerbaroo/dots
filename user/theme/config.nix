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
  # Colloid compiles the flavour's colours into its stylesheets and SVG assets,
  # so GTK does not follow desktop.theme.palette (see desktop.theme.paletteChanges).
  # Rewrite the colours that differ.
  #
  # Only regular files are touched: each variant's gtk.css is a relative symlink
  # into the shared stylesheets, which stays valid inside the copy and picks up
  # the rewritten content, so editing it too would only turn the link into a
  # duplicate. Nothing to rewrite means the original package, untouched.
  themePkg =
    if config.desktop.theme.paletteChanges == { } then
      colloid
    else
      pkgs.runCommandLocal "${colloid.name}-repalette" { } ''
        cp -r ${colloid} $out
        chmod -R u+w $out
        find $out -type f \( -name '*.css' -o -name '*.svg' -o -name 'gtkrc' \) -print0 \
          | xargs -0 --no-run-if-empty sed -i ${
            lib.concatMapStringsSep " " (colour: "-e 's/${colour.from}/${colour.to}/gI'") (
              lib.attrValues config.desktop.theme.paletteChanges
            )
          }
      '';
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
