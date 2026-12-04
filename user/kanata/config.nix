{ ... }:
let
  config = builtins.readFile ./config.kbd;
  extraDefCfg = ''
    concurrent-tap-hold yes
    process-unmapped-keys yes
  '';
  pathInHome = ".config/kanata/config.kbd";
in
{
  config.home.file.${pathInHome}.text = ''
    (defcfg
      ${extraDefCfg}
    )

    ${config}
  '';
}
