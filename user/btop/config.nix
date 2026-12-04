{ config, ... }:
{
  config = {
    programs.btop = {
      enable = true;
      package = config.desktop.btop.package;
      settings = {
        theme_background = false;
        vim_keys = true;
      };
    };
  };
}
