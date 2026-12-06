{
  description = "nix-darwin system flake";

  inputs = {
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:LnL7/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs-darwin";
    home-manager-darwin.url = "github:nix-community/home-manager/release-26.05";
    home-manager-darwin.inputs.nixpkgs.follows = "nixpkgs-darwin";
  };

  outputs =
    inputs@{
      self,
      nixpkgs-darwin,
      nixpkgs-unstable,
      nix-darwin,
      home-manager-darwin,
      ...
    }:
    let
      overlays = [
        (import ./overlays/local.nix)
        (import ./overlays/override.nix)
      ];
      username = "smancill";
    in
    {
      darwinConfigurations.macbook-pro-intel = nix-darwin.lib.darwinSystem {
        system = "x86_64-darwin";
        modules = [
          ./system/darwin.nix
          home-manager-darwin.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${username} = import ./home/darwin.nix;
            home-manager.extraSpecialArgs = {
              unstable = import nixpkgs-unstable {
                system = "x86_64-darwin";
                overlays = [ (import ./overlays/unstable.nix) ];
              };
            };
          }
          ({
            nixpkgs.overlays = overlays;
            nixpkgs.config = {
              allowUnfree = true;
            };
          })
        ];
        specialArgs = {
          inherit inputs username;
          hostname = "tatooine";
        };
      };

      darwinConfigurations.macbook-pro-m4 = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        modules = [
          ./system/darwin.nix
          home-manager-darwin.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${username} = import ./home/darwin.nix;
            home-manager.extraSpecialArgs = {
              unstable = import nixpkgs-unstable {
                system = "aarch64-darwin";
                overlays = [ (import ./overlays/unstable.nix) ];
              };
            };
          }
          ({
            nixpkgs.overlays = overlays;
            nixpkgs.config = {
              allowUnfree = true;
            };
          })
        ];
        specialArgs = {
          inherit inputs username;
          hostname = "mustafar";
        };
      };
    };
}
