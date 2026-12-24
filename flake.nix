{
  description = "Minimal NixOS workstation";

  nixConfig = {
    extra-substituters = [
      "https://cache.numtide.com"
      "https://noctalia.cachix.org"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:danth/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    apple-fonts = {
      url = "github:Lyndeno/apple-fonts.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    tela-circle-icons = {
      url = "github:vinceliuice/Tela-circle-icon-theme";
      flake = false;
    };

    niri = {
      url = "github:epireyn/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix";
    };

    noctalia-community-plugins = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };

    nsticky = {
      url = "github:lonerOrz/nsticky";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
    };
  };

  outputs = inputs @ {
    nixpkgs,
    home-manager,
    ...
  }: let
    # Every host shares the same NixOS modules and Home Manager user; only the
    # directory under hosts/ (hardware, GPU, hostname) differs.
    mkHost = hostDir: let
      hostVars = import ./hosts/${hostDir}/vars.nix;
    in
      nixpkgs.lib.nixosSystem {
        system = hostVars.system;
        specialArgs = {inherit inputs hostVars;};
        modules = [
          ./hosts/${hostDir}
          inputs.niri.nixosModules.niri
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "backup";
            home-manager.extraSpecialArgs = {
              inherit inputs hostVars;
              userVars = import ./users/admin/vars.nix;
            };
            home-manager.users.admin = import ./users/admin/home.nix;
          }
        ];
      };
  in {
    formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.alejandra;

    # Attribute names match each host's networking.hostName, so
    # `nixos-rebuild --flake /etc/dotfiles` picks the right one automatically.
    nixosConfigurations = {
      machine = mkHost "laptop"; # Dell XPS
      tinypc = mkHost "tinypc"; # HP EliteDesk 800, i7-9700
    };
  };
}
