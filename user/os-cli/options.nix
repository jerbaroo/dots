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
            };
          };
        };
      };
    };
  };
}
