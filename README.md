![image](https://github.com/jerbaroo/nixos/assets/6631452/a53036a8-82a4-4287-acfd-e6edaac9eb00)

## Organization

- `desktop/`: window-manager-agnostic options and defaults.
- `user/`: Home-Manager configuration.
- `system/`: NixOS configuration.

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
  - `home-manager switch --flake .#jeremy-barisch-rooney@ubuntu`
- Add a Niri desktop entry: `/usr/share/wayland-sessions/niri.desktop`
    ``` ini
    [Desktop Entry]
    Name=Niri
    Exec=/home/jeremy-barisch-rooney/.nix-profile/bin/niri-session
    Type=Application
    ```

You can also start Niri with `niri-session` from a TTY.

## Pre-commit
``` bash
pre-commit install # Only once.
pre-commit run --all-files
```

### Evaluating

``` bash
nix eval --show-trace --raw '.#homeConfigurations."user@host".activationPackage.drvPath'
```
