{
  description = "Chawan with more modern CSS (personal fork)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAllSystems = f: lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});

      # Reuses the nixpkgs recipe, with the source of this repository.
      chawanFor =
        pkgs:
        pkgs.chawan.overrideAttrs {
          version = "0.5.5-kyamel";
          src = self;
          # `cha --version` reports the upstream version.
          doInstallCheck = false;
        };
    in
    {
      overlays.default = _final: prev: { chawan = chawanFor prev; };

      packages = forAllSystems (pkgs: rec {
        chawan = chawanFor pkgs;
        default = chawan;
      });

      checks = forAllSystems (pkgs: {
        layout =
          pkgs.runCommand "chawan-layout-tests"
            {
              nativeBuildInputs = [ pkgs.diffutils ];
              CHA = lib.getExe self.packages.${pkgs.stdenv.hostPlatform.system}.default;
            }
            ''
              export HOME=$TMPDIR
              cp -r ${./test/layout} layout
              chmod -R u+w layout
              cd layout
              sh ./run.sh
              touch $out
            '';
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          inputsFrom = [ pkgs.chawan ];
          packages = [ pkgs.pandoc ];
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt);
    };
}
