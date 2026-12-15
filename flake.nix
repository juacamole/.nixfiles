{
  description = "NixOS config juacamole";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-claude.url = "github:nixos/nixpkgs/nixos-unstable";
    apple-silicon.url = "github:nix-community/nixos-apple-silicon";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    allam = {
      url = "github:juacamole/allam";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    honeypatch = {
      url = "git+file:///home/kuan/honeypatch";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    workbench = {
      url = "github:juacamole/workbench/v1.3.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    actions-preview = {
      url = "github:aznhe21/actions-preview.nvim";
      flake = false;
    };
    quire = {
      url = "github:juacamole/quire";
      flake = false;
    };
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    gazelle.url = "github:Zeus-Deus/gazelle-tui";
  };

  outputs = { self, nixpkgs, home-manager, ... }@inputs:
    let
      username = "kuan";
    in {
      nixosConfigurations.salz = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs username; };
        modules = [
          ./hardware.nix
          home-manager.nixosModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "backup";
              extraSpecialArgs = { inherit inputs username; };
              users.${username}.imports = [ ./home ];
            };
          }
        ];
      };

      templates = {
        rust = { path = ./templates/rust; description = "Rust dev shell"; };
        c = { path = ./templates/c; description = "C dev shell"; };
        cpp = { path = ./templates/cpp; description = "C++ dev shell"; };
        java = { path = ./templates/java; description = "Java dev shell"; };
        python = { path = ./templates/python; description = "Python dev shell with numpy"; };
        generic = { path = ./templates/generic; description = "Generic dev shell"; };
        default = self.templates.generic;
      };
    };
}
