{ config, lib, ... }:
{
  options.desktop.browser = {
    cmd = lib.mkOption {
      default = "${config.programs.firefox.finalPackage}/bin/firefox";
      description = "Command to open a browser";
      type = lib.types.str;
    };
    cmd2 = lib.mkOption {
      default = "chromium";
      description = "Command to open another browser";
      type = lib.types.str;
    };
    firefox.theme = lib.mkOption {
      default = "dark";
      description = ''
        Firefox UI theme: "dark", "light", or "alpenglow".
        Existing profiles may need the built-in theme enabled once in Firefox's
        Themes page; setting the preference alone does not always activate it.
      '';
      type = lib.types.enum [
        "alpenglow"
        "dark"
        "light"
      ];
    };
    homepage = lib.mkOption {
      default = "https://google.com";
      description = "Homepage";
      type = lib.types.str;
    };
  };
}
