{
  programs.direnv = {
    config.global = {
      hide_env_diff = true;
      log_format = "-";
    };
    enable = true;
    nix-direnv.enable = true;
  };
}
