# Evaluates a project's dev shell with this module. Nothing is built.
{
  pkgs,
  nixpkgs,
  flake-parts,
  flakeModule,
}: let
  inherit (pkgs) lib;
  inherit (pkgs.stdenv.hostPlatform) system;

  # mkFlake wants a flake's inputs, with self among them.
  fakeInputs = {
    inherit nixpkgs;
    self = {
      inputs = {inherit nixpkgs;};
      outPath = ./..;
    };
  };

  evaluates = perSystem: let
    project = flake-parts.lib.mkFlake {inputs = fakeInputs;} {
      imports = [flakeModule];
      systems = [system];
      inherit perSystem;
    };
  in
    (builtins.tryEval project.devShells.${system}.default.drvPath).success;

  cases = {
    default = evaluates {};
    vendor = evaluates {
      cpts-vs-base.vendor.raylib = {
        src = "${pkgs.raylib.src}";
        paths = ["src" "LICENSE"];
      };
    };
    cmake-fails = !evaluates {nix-base.cmake.enable = true;};
  };

  failed = lib.attrNames (lib.filterAttrs (_: ok: !ok) cases);
in
  if failed == []
  then pkgs.runCommand "cpts-vs-base-eval" {} "touch $out"
  else throw "cpts-vs-base eval tests failed: ${lib.concatStringsSep ", " failed}"
