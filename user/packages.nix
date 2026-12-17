# Install general user applications.
{ pkgs, ... }:
let
  ghcidPoll = pkgs.writeShellScriptBin "ghcid" ''
    ${pkgs.ghcid}/bin/ghcid --poll "$@"
  '';
in
{
  home.packages = with pkgs; [
    bacon # mmmmm
    brightnessctl # 🔆🔆🔆
    ddcutil # Monitor brightness over DDC (menu bar).
    gh # Slop Hub.
    ghc # Glorious Haskell Compiler.
    ghcidPoll # Ole reliable.
    gcc # GNU Compiler Collection.
    jq # JSON processor.
    niv # Nix dependency manager.
    nixfmt # Nix formatter.
    nix-output-monitor # Pretty nix command info.
    nix-tree # Nix dependency browser.
    nh # Nix helper.
    opencode # Skynet.
    pandoc # Document converter.
    pgcli # PG CLI.
    pre-commit # House cleaning.
    proton-pass # Say friend and enter.
    python3 # For quick scripts.
    python3Packages.black # Python formatter.
    shellcheck # Shell script analyser.
    shfmt # Shell parser and formatter.
    spotify # Music player.
    unzip # Unzip zip files.
    watchexec # exec on file-change.
    wev # Wayland event viewer.
    wl-clipboard # Wayland command-line copy and paste.
  ];
}
