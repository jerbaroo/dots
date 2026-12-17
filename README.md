![image](https://github.com/jerbaroo/nixos/assets/6631452/a53036a8-82a4-4287-acfd-e6edaac9eb00)

## Organization

- `desktop/`: application-agnostic desktop configuration. In here you will find
  high-level options like fonts and window gap size, without mention of specific
  apps. These are the kind of things you would expect to see in a settings app.
  - TODO organize the files into groups as they would be in a settings app.
- `user/`: My Home-Manager configuration. Options from `desktop/` are piped into
  application-specific settings, along with further application configuration.
- `system/`: NixOS configuration. This imports the Home Manager configuration
  from `user/`, along with further system-level configuration.
- `hm-configs.nix`, machine-specific Home Manager configurations.
- `nixos-configs.nix`, NixOS configurations.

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
- Add an Umbriel desktop entry: `/usr/share/wayland-sessions/umbriel.desktop`
    ``` ini
    [Desktop Entry]
    Name=Umbriel
    Exec=/home/jeremy-barisch-rooney/.nix-profile/bin/start-umbriel
    Type=Application
    ```

You can also start Umbriel with `start-umbriel` from a TTY.

## Development

### Pre-commit
``` bash
pre-commit install # Only once.
pre-commit run --all-files
```

### Evaluating

``` bash
nix eval --show-trace --raw '.#homeConfigurations."user@host".activationPackage.drvPath'
```
