{
  description = "nix-base plus premake5 and a Visual Studio solution, for CptS projects graded on Windows";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    nix-base = {
      # Over SSH because the repo is private; if it goes public, use github:benjaminchocolate/nix-base
      url = "git+ssh://git@github.com/benjaminchocolate/nix-base";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
  };

  outputs = inputs @ {
    flake-parts,
    nix-base,
    ...
  }: let
    # Brings nix-base along, so a project needs only this repo as an input
    flakeModule.imports = [
      nix-base.flakeModules.default
      ./modules/vs.nix
    ];
  in
    flake-parts.lib.mkFlake {inherit inputs;} {
      # Only nix-base here: this repo has no C++ of its own to build
      imports = [nix-base.flakeModules.default];

      flake = {
        flakeModules.default = flakeModule;
        templates.default = {
          path = ./templates/default;
          description = "C++ project that also opens in Visual Studio";
          welcomeText = ''
            Rename the workspace in premake5.lua, then run `direnv allow` and `just run`.
            `just gen-vs` writes the Visual Studio solution to vs/.
          '';
        };
      };

      perSystem = {pkgs, ...}: {
        checks.eval = import ./tests/eval.nix {
          inherit pkgs flake-parts flakeModule;
          inherit (inputs) nixpkgs;
        };
      };
    };
}
