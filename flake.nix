{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-darwin"
        "x86_64-linux"
      ];
      perSystem =
        {
          pkgs,
          ...
        }:
        let
          nightly = {
            x86_64-linux = {
              archive = "roc_nightly-linux_x86_64-2026-12-26-fe36e5c.tar.gz";
              hash = "sha256-DOOU0VpikyC3egRF4kb2b/8IKwypyqgor9eZq90nzB0=";
              directory = "roc_nightly-linux_x86_64-2026-12-26-fe36e5c";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-26-fe36e5c.tar.gz";
              hash = "sha256-aMgp4amn5bd6N4sZR6Aj+keZISpuJgSei6pZdkNr6GQ=";
              directory = "roc_nightly-linux_arm64-2026-12-26-fe36e5c";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-26-fe36e5c.tar.gz";
              hash = "sha256-VuUU/ewNmRO5nltzyNKGOOuA0PKy6uuapp4+P1T3Su0=";
              directory = "roc_nightly-macos_x86_64-2026-12-26-fe36e5c";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-26-fe36e5c.tar.gz";
              hash = "sha256-jNl2R1dXCntX6+7nxcWU90FuTAj572wUJLqIg+2IKks=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-26-fe36e5c";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-26-fe36e5c";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-26-fe36e5c/${nightly.archive}";
              inherit (nightly) hash;
            };
            dontBuild = true;
            unpackPhase = "tar -xzf $src";
            sourceRoot = ".";
            installPhase = ''
              mkdir -p $out/bin $out/lib
              install -m755 ${nightly.directory}/roc $out/bin/roc
              cp -R ${nightly.directory}/lib/. $out/lib/
            '';
          };
        in
        {
          devShells.default = pkgs.mkShell {
            name = "roc-random";
            packages = [
              roc-nightly
              pkgs.actionlint
              pkgs.nixfmt-rfc-style
              pkgs.nodePackages.prettier
            ];
          };
          formatter = pkgs.nixfmt-rfc-style;
        };
    };
}
