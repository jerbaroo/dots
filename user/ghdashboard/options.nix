{ config, lib, ... }:
{
  options.desktop.ghdashboard = {
    enable = lib.mkOption {
      default = true;
      description = "Port to serve the GitHub Dashboard on.";
      type = lib.types.bool;
    };
    port = lib.mkOption {
      default = 1234;
      description = "Port to serve the GitHub Dashboard on.";
      type = lib.types.port;
    };
    readToken = lib.mkOption {
      default = "/home/${config.desktop.username}/.config/read-ghdashboard-token.sh";
      description = "Path to script that returns a GitHub token.";
      type = lib.types.str;
    };
  };
}
