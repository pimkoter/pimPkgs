{
  description = "Custom nixpkgs input with my overrides";

  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    my-nixos = {
      url = "github:pimkoter/Nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    let
      mkPkgs =
        { system, ... }@args:
        import inputs.nixpkgs (
          args
          // {
            overlays = [
              (final: prev: inputs.my-nixos.packages.${system})
            ]
            ++ (args.overlays or [ ]);
          }
        );
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];

      perSystem = { system, ... }: {
        legacyPackages = mkPkgs { inherit system; };
      };

      flake = {
        lib = inputs.nixpkgs.lib // {
          inherit mkPkgs;
        };
        overlays.default = final: prev: inputs.my-nixos.packages.${prev.stdenv.hostPlatform.system};
      };
    };
}
