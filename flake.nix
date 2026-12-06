{
  description = "nix-darwin system flake";

  inputs = {
    nixpkgs-nixos.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:LnL7/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs-darwin";
    home-manager-nixos.url = "github:nix-community/home-manager/release-26.11";
    home-manager-nixos.inputs.nixpkgs.follows = "nixpkgs-nixos";
    home-manager-darwin.url = "github:nix-community/home-manager/release-26.11";
    home-manager-darwin.inputs.nixpkgs.follows = "nixpkgs-darwin";
  };

  outputs =
    inputs@{
      self,
      nixpkgs-nixos,
      nixpkgs-darwin,
      nixpkgs-unstable,
      nix-darwin,
      home-manager-nixos,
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
      nixosConfigurations.macbook-pro-intel = nixpkgs-nixos.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./system/nixos.nix
          home-manager-nixos.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${username} = import ./home/nixos.nix;
            home-manager.extraSpecialArgs = {
              unstable = import nixpkgs-unstable {
                system = "x86_64-linux";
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
