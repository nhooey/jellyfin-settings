{
  description = "jellyfin-settings: declare Jellyfin's settings and apply them through its REST API";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    systems.url = "github:nix-systems/default";
  };

  outputs =
    {
      self,
      flake-parts,
      systems,
      ...
    }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = import systems;
      imports = [
        inputs.flake-parts.flakeModules.partitions
      ];

      partitionedAttrs = {
        checks = "dev";
        devShells = "dev";
        formatter = "dev";
      };

      partitions.dev = {
        extraInputsFlake = ./dev;
        module = {
          imports = [ ./dev/flake-module.nix ];
        };
      };

      # services.jellyfin-settings, for Home Manager:
      #     imports = [ inputs.jellyfin-settings.homeModules.default ];
      #     services.jellyfin-settings = { enable = true; apiKey.item = "<id>"; ... };
      flake.homeModules.default = import ./nix/modules/home-manager/default.nix self;

      perSystem =
        { pkgs, ... }:
        {
          # The unit tests run in the package's build.
          packages.default = pkgs.callPackage ./nix/packages/default.nix { };
        };
    };
}
