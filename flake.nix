{
  description = "NixOS";
  inputs = {
    home-manager = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:nix-community/home-manager/master";
    };
    luciole = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:noctalia-dev/luciole";
    };
    nix-doom-emacs-unstraightened = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "git+https://github.com/marienz/nix-doom-emacs-unstraightened";
    };
    nixgl.url = "github:nix-community/nixGL";
    noctalia = {
      inputs.nixpkgs.follows = "nixpkgs";
      url = "github:noctalia-dev/noctalia";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs_latest.url = "github:NixOS/nixpkgs/nixos-unstable";
    spicetify.url = "github:Gerg-L/spicetify-nix";
  };
  outputs =
    inputs:
    let
      hmConfigs = import ./hm-configs.nix { inherit inputs; };
      # Import a package set, setting system architecture and unfree predicate.
      mkPkgs =
        nixpkgs: allowUnfreePredicate:
        import nixpkgs {
          config.allowUnfreePredicate = allowUnfreePredicate;
          system = "x86_64-linux";
        };
      nixosConfigs = import ./nixos-configs.nix { inherit inputs; };
      # Arguments we pass both to NixOS and to Home Manager.
      sharedArgs = allowUnfreePredicate: {
        accent = "yellow";
        doomModule = inputs.nix-doom-emacs-unstraightened.homeModule;
        themeName = "gilded";
        luciole = inputs.luciole;
        noctalia = inputs.noctalia;
        pkgs_latest = mkPkgs inputs.nixpkgs_latest allowUnfreePredicate;
        spicetify = inputs.spicetify;
        stateVersion = "26.11";
        system = "x86_64-linux";
      };
    in
    {
      nixosConfigurations = builtins.listToAttrs (
        map (nixosConfig: {
          name = "${nixosConfig.hostname}";
          value = inputs.nixpkgs.lib.nixosSystem {
            modules = [
              ./system/nixos.nix
              inputs.home-manager.nixosModules.home-manager
              {
                home-manager.extraSpecialArgs = sharedArgs nixosConfig.allowUnfreePredicate;
              }
            ];
            specialArgs = {
              inherit (sharedArgs nixosConfig.allowUnfreePredicate)
                accent
                themeName
                stateVersion
                ;
            }
            // nixosConfig;
          };
        }) nixosConfigs
      );
      homeConfigurations = builtins.listToAttrs (
        map (hmConfig: {
          name = "${hmConfig.username}@${hmConfig.hostname}";
          value = inputs.home-manager.lib.homeManagerConfiguration {
            pkgs = mkPkgs inputs.nixpkgs hmConfig.allowUnfreePredicate;
            extraSpecialArgs = sharedArgs hmConfig.allowUnfreePredicate;
            modules = [
              hmConfig.homeConfig
              ./user/home.nix
            ];
          };
        }) hmConfigs
      );
    };
}
