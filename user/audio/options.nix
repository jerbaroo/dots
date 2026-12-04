{ lib, ... }:
{
  options.desktop.audio = {
    guiCmd = lib.mkOption {
      description = "Command to start the audio GUI.";
      readOnly = true;
      type = lib.types.str;
    };
    guiTitle = lib.mkOption {
      description = "Window title for the audio GUI.";
      readOnly = true;
      type = lib.types.str;
    };
  };
}
