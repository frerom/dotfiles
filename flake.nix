{
  description = "Flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Keep-style checklists at lists.frerom.se (private repo ~/lists), fetched
    # with frerom's SSH key, so rebuild as frerom: nixos-rebuild ... --sudo
    # Deploy a new version with: nix flake update lists
    lists.url = "git+ssh://git@github.com/frerom/lists";
    lists.inputs.nixpkgs.follows = "nixpkgs";

    # Experimental: lists stored in Proton Drive, at lists-proton.frerom.se
    # (branch proton of ~/lists). Deploy with: nix flake update lists-proton
    lists-proton.url = "git+ssh://git@github.com/frerom/lists?ref=proton";
    lists-proton.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, home-manager, lists, lists-proton }:
  let
    system = "x86_64-linux";

    mkHost = hostName: extraModules: nixpkgs.lib.nixosSystem {
      inherit system;
      modules = [
        ./hosts/${hostName}/configuration.nix

        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.frerom = ./home.nix;
        }
      ] ++ extraModules;
    };

    linux-config = home-manager.lib.homeManagerConfiguration {
      pkgs = import nixpkgs { inherit system; };
      modules = [ ./home.nix ];
    };
  in
  {
    nixosConfigurations = {
      office   = mkHost "office" [ ];
      thinkpad = mkHost "thinkpad" [ ];
      server   = mkHost "server" [ lists.nixosModules.default lists-proton.nixosModules.proton ];

      # Custom installer ISO with SSH auto-enabled
      installer = nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [ ./iso/installer.nix ];
      };
    };

    defaultPackage.${system} = linux-config.activationPackage;
  };
}
