![image](https://github.com/jerbaroo/nixos/assets/6631452/a53036a8-82a4-4287-acfd-e6edaac9eb00)

## Organization

`desktop/` defines and applies shared, window-manager-agnostic desktop preferences,
while `user/` holds personal choices and application-specific integrations.

## Install

### NixOS
- Install NixOS.
- Install this NixOS config:
  - `sudo rm -rf /etc/nixos`
  - `git clone https://github.com/jerbaroo/dots && cd dots`
  - `sudo nixos-generate-config --show-hardware-config > system/hardware-configuration.nix`
  - `sudo nixos-rebuild switch --flake .#nixos`

### Other OSes 
- Install home-manager.
- Install this home-manager config:
  - `git clone https://github.com/jerbaroo/dots && cd dots`
  - `home-manager --flake .#jer@nixos switch`
- Add hyprland desktop entry: `/usr/share/wayland-sessions/hyprland.desktop`
    ``` yaml
    [Desktop Entry]
    Name=Hyprland
    Comment=An intelligent dynamic tiling Wayland compositor
    Exec=/home/jer/.nix-profile/bin/start-hyprland
    Type=Application
    ```
- Install NixGL: `nix profile install github:guibou/nixGL --impure`

You may need to run `start-hyprland [--no-nixgl]` from a TTY once, or try
a different display manager, or just start hyprland from the TTY.

## Pre-commit
``` bash
pre-commit install # Only once.
pre-commit run --all-files
```

### Evaluating

``` bash
NIXPKGS_ALLOW_UNFREE=1 nix eval --impure --show-trace --raw \
  '.#homeConfigurations."user@host".activationPackage.drvPath'
```
