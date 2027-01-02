{
  description = "id_vatlas: Atlas, a native desktop graph browser for everything your coding agents do";

  # Consumers set `inputs.nixpkgs.follows`, so this pin only matters for
  # building the repository on its own. The flake takes nothing from devenv:
  # devenv.nix is the development environment, this file is what consumers get.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {
    self,
    nixpkgs,
  }: let
    # A Wayland/X11 desktop app on egui and OpenGL: Linux only for now.
    systems = ["x86_64-linux" "aarch64-linux"];
    forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
  in {
    packages = forAllSystems (pkgs: rec {
      id_vatlas = pkgs.callPackage ./nix/package.nix {};
      default = id_vatlas;
    });

    overlays.default = final: _prev: {
      id_vatlas = final.callPackage ./nix/package.nix {};
    };

    checks = forAllSystems (pkgs: {
      # The package builds with its tests on (nix/package.nix: doCheck),
      # the headless screenshot test among them.
      package = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
    });

    formatter = forAllSystems (pkgs: pkgs.alejandra);
  };
}
