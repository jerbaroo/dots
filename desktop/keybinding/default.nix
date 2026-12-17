{ lib, ... }:
let
  # Actions describe desktop intent; compositors translate them to native actions.
  bindings = [
    {
      key = "XF86MonBrightnessDown";
      action = "brightness-down";
    }
    {
      key = "XF86MonBrightnessUp";
      action = "brightness-up";
    }
    {
      key = "XF86AudioMute";
      action = "audio-mute";
    }
    {
      key = "XF86AudioLowerVolume";
      action = "volume-down";
    }
    {
      key = "XF86AudioRaiseVolume";
      action = "volume-up";
    }
    {
      key = "XF86AudioPlay";
      action = "media-toggle";
    }
    {
      key = "XF86AudioNext";
      action = "media-next";
    }
    {
      key = "XF86AudioPrev";
      action = "media-previous";
    }

    {
      key = "Mod+Return";
      action = "terminal";
    }
    {
      key = "Mod";
      action = "launcher";
    }
    {
      key = "Mod+Q";
      action = "window-close";
    }
    {
      key = "Mod+Escape";
      action = "session-quit";
    }
    {
      key = "Mod+Shift+Escape";
      action = "shortcuts-inhibit";
    }

    {
      key = "Mod+Left";
      action = "focus-left";
    }
    {
      key = "Mod+Down";
      action = "focus-down";
    }
    {
      key = "Mod+Up";
      action = "focus-up";
    }
    {
      key = "Mod+Right";
      action = "focus-right";
    }
    {
      key = "Mod+H";
      action = "focus-left";
    }
    {
      key = "Mod+J";
      action = "focus-down-or-workspace";
    }
    {
      key = "Mod+K";
      action = "focus-up-or-workspace";
    }
    {
      key = "Mod+L";
      action = "focus-right";
    }
    {
      key = "Mod+F1";
      action = "focus-next";
    }
    {
      key = "Mod+Shift+Left";
      action = "column-move-left";
    }
    {
      key = "Mod+Shift+Down";
      action = "window-move-down";
    }
    {
      key = "Mod+Shift+Up";
      action = "window-move-up";
    }
    {
      key = "Mod+Shift+Right";
      action = "column-move-right";
    }
    {
      key = "Mod+WheelUp";
      action = "focus-left";
    }
    {
      key = "Mod+WheelDown";
      action = "focus-right";
    }

    {
      key = "Mod+T";
      action = "floating";
    }
    {
      key = "Mod+Shift+T";
      action = "focus-switch-floating";
    }
    {
      key = "Mod+P";
      action = "pin";
    }
    {
      key = "Mod+F";
      action = "fullscreen";
    }
    {
      key = "Mod+Ctrl+F";
      action = "maximize";
    }
    {
      key = "Mod+M";
      action = "maximize-to-edges";
    }
    {
      key = "Mod+R";
      action = "width-cycle";
    }
    {
      key = "Mod+Shift+R";
      action = "width-cycle-back";
    }
    {
      key = "Mod+Minus";
      action = "width-decrease";
    }
    {
      key = "Mod+Equal";
      action = "width-increase";
    }
    {
      key = "Mod+Ctrl+Minus";
      action = "height-decrease";
    }
    {
      key = "Mod+Ctrl+Equal";
      action = "height-increase";
    }
    {
      key = "Mod+Comma";
      action = "consume-left";
    }
    {
      key = "Mod+Period";
      action = "consume-right";
    }
    {
      key = "Mod+Ctrl+Comma";
      action = "consume-from-left";
    }
    {
      key = "Mod+Ctrl+Period";
      action = "consume-from-right";
    }
    {
      key = "Mod+W";
      action = "tabs";
    }
    {
      key = "Mod+Alt+Right";
      action = "tab-next";
    }
    {
      key = "Mod+Alt+Left";
      action = "tab-previous";
    }
    {
      key = "Mod+O";
      action = "overview";
    }

    {
      key = "Mod+Shift+Space";
      action = "scratchpad-move";
    }
    {
      key = "Mod+Space";
      action = "scratchpad-toggle";
    }
    {
      key = "Mod+Ctrl+Space";
      action = "scratchpad-restore";
    }
    {
      key = "Mod+Tab";
      action = "scratchpad-next";
    }
  ];
in
{
  options.desktop.keybindings = lib.mkOption {
    default =
      map (binding: {
        inherit (binding) key;
        action.type = binding.action;
      }) bindings
      ++ lib.concatMap (n: [
        {
          key = "Mod+${toString n}";
          action = {
            type = "workspace-switch";
            workspace = n;
          };
        }
        {
          key = "Mod+Shift+${toString n}";
          action = {
            type = "workspace-move-window";
            workspace = n;
          };
        }
      ]) (lib.range 1 9);
    description = "Desktop shortcuts expressed as actions for each compositor to translate.";
    type = lib.types.listOf (
      lib.types.submodule {
        options = {
          action = lib.mkOption {
            type = import ./types.nix { inherit lib; };
          };
          key = lib.mkOption { type = lib.types.str; };
        };
      }
    );
  };
}
