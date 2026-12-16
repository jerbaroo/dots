{
  accent,
  config,
  flavor,
  lib,
  pkgs,
  spicetify,
  stateVersion,
  system,
  ...
}:
{
  # Set Home Manager options using module parameters.
  desktop = {
    spicetify.packages = spicetify.legacyPackages.${system};
    # Theme options taken as parameters because, either they are shared with
    # NixOS, or they come from "inputs".
    theme = { inherit accent flavor; };
  };
  home = {
    homeDirectory = "/home/${config.desktop.username}";
    stateVersion = stateVersion;
    username = "${config.desktop.username}";
  };
  imports = [
    # 3rd-party Home Manager modules.
    spicetify.homeManagerModules.default

    # Define common Home Manager options.
    ../desktop
    ./options.nix

    # Personal Home Manager modules.
    ./agents.nix
    ./audio
    ./btop
    ./bluetooth
    ./browser
    ./direnv.nix
    ./emacs/emacs.nix
    ./eza.nix
    ./fish
    ./fonts
    ./genericLinux
    ./ghostty
    ./ghdashboard
    ./git.nix
    ./kanata
    ./kitty
    ./lock
    ./luciole.nix
    ./openrgb
    ./os-cli
    ./neovim.nix
    ./niri.nix
    ./packages.nix
    ./qt.nix
    ./noctalia.nix
    ./spicetify
    ./starship.nix
    ./startup.nix
    ./swaync.nix
    ./portal.nix
    ./theme
    ./tmux
    ./wallpaper.nix
    ./wlogout.nix
  ];
  programs.home-manager.enable = true;
  xdg.configFile."mpv/mpv.conf".text = ''
    panscan=0
    script-opts-append=dynamic_crop-mode=4
    target-colorspace-hint=auto
    target-colorspace-hint-mode=source
    vo=gpu-next
  '';
  xdg.configFile."mpv/scripts/dynamic-crop.lua".source = pkgs.fetchurl {
    hash = "sha256-My8xSzJGF9cDjADDraCNJXFg4QdmyAGADb3qMl/hECI=";
    url = "https://raw.githubusercontent.com/Ashyni/mpv-scripts/d3f5685f5209ae548f8398b21d4dcbbea766d076/dynamic-crop.lua";
  };
  xdg.configFile."yazi/yazi.toml".text = ''
    [mgr]
    sort_by = "alphabetical"
    sort_dir_first = false
    sort_sensitive = false
  '';
  xdg.mimeApps.defaultApplications = {
    "video/matroska" = [ "mpv.desktop" ];
    "video/mp4" = [ "mpv.desktop" ];
    "video/webm" = [ "mpv.desktop" ];
    "video/x-matroska" = [ "mpv.desktop" ];
  };
}
