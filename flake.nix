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
              archive = "roc_nightly-linux_x86_64-2026-11-30-67e986d.tar.gz";
              hash = "sha256-/384nAh1rZvqZlR/mANsKVP5gPZ+XsDUVhhKjRzfrSg=";
              directory = "roc_nightly-linux_x86_64-2026-11-30-67e986d";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-11-30-67e986d.tar.gz";
              hash = "sha256-gGB+3s+4EaaVOsfEDrzb08RvaehtRl6EYsqI2h33QTY=";
              directory = "roc_nightly-linux_arm64-2026-11-30-67e986d";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-11-30-67e986d.tar.gz";
              hash = "sha256-Wfuz8vc4gQ9ZqcNhcAhMaglIPRXXUSrJg0149c423dI=";
              directory = "roc_nightly-macos_x86_64-2026-11-30-67e986d";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-11-30-67e986d.tar.gz";
              hash = "sha256-b5UBCXpw8R/4lAjj1OHg+oBImZefUo1TJGmHO9QdO84=";
              directory = "roc_nightly-macos_apple_silicon-2026-11-30-67e986d";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-11-30-67e986d";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-11-30-67e986d/${nightly.archive}";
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
