{
  description = "A C++ school project, graded in Visual Studio";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    cpts-vs-base = {
      # Over SSH because the repo is private; if it goes public, use github:benjaminchocolate/cpts-vs-base
      url = "git+ssh://git@github.com/benjaminchocolate/cpts-vs-base";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;} {
      imports = [inputs.cpts-vs-base.flakeModules.default];

      # Change the C++ version here and in premake5.lua
      perSystem.nix-base.languages.c.compileFlags = ["-std=c++23" "-Iinclude"];
    };
}
