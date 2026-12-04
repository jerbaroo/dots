{
  config,
  lib,
  pkgs,
  ...
}:
let
  cli = import ./package.nix { inherit config pkgs; };
  mkCmd = args: "${cli}/bin/os ${args}";
in
{
  # Commands available via CLI in type-safe wrappers.
  # TODO avoid going through Python.
  options.desktop.cli = lib.mkOption {
    description = "Nix interface to the CLI.";
    type = lib.types.submodule {
      options = {
        home.switch = lib.mkOption {
          default = mkCmd "home switch";
          description = "Switch home-manager configuration.";
          readOnly = true;
          type = lib.types.str;
        };
        monitor.current = lib.mkOption {
          default = mkCmd "monitor current";
          description = "Inspect current monitor.";
          readOnly = true;
          type = lib.types.str;
        };
        nixos.switch = lib.mkOption {
          default = mkCmd "nixos switch";
          description = "Switch the NixOS configuration.";
          readOnly = true;
          type = lib.types.str;
        };
        screenshot = lib.mkOption {
          default = mkCmd "screenshot";
          description = "Take a screenshot.";
          readOnly = true;
          type = lib.types.str;
        };
        ui = lib.mkOption {
          description = "GUI commands.";
          type = lib.types.submodule {
            options = {
              reload = lib.mkOption {
                default = mkCmd "ui reload";
                description = "Reload the desktop UI.";
                readOnly = true;
                type = lib.types.str;
              };
              appLauncher.toggle = lib.mkOption {
                default = mkCmd "ui app-launcher toggle";
                description = "Toggle the app launcher.";
                readOnly = true;
                type = lib.types.str;
              };
              lockScreen.toggle = lib.mkOption {
                default = mkCmd "ui lock-screen toggle";
                description = "Toggle the lock screen.";
                readOnly = true;
                type = lib.types.str;
              };
              menuBar.toggle = lib.mkOption {
                default = mkCmd "ui menu-bar toggle";
                description = "Toggle the menu bar.";
                readOnly = true;
                type = lib.types.str;
              };
            };
          };
        };
      };
    };
  };
}
