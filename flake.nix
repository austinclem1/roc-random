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
              archive = "roc_nightly-linux_x86_64-2026-12-24-34a1cb1.tar.gz";
              hash = "sha256-oaPDx9/p4GxgUwlZL/82oes9mMKcc5d9Z2k0lprUJD0=";
              directory = "roc_nightly-linux_x86_64-2026-12-24-34a1cb1";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-24-34a1cb1.tar.gz";
              hash = "sha256-fhQVUyR/R5+FPSmHou+vcAvzO91SSyEYk9serZA1x00=";
              directory = "roc_nightly-linux_arm64-2026-12-24-34a1cb1";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-24-34a1cb1.tar.gz";
              hash = "sha256-LJUrVab1jgM02j3ZAih5LxQwXZ12Q18kRVt6Lhhjr2A=";
              directory = "roc_nightly-macos_x86_64-2026-12-24-34a1cb1";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-24-34a1cb1.tar.gz";
              hash = "sha256-9YIv/RAraw0MvJzZEI8WnjZ/7gMzPV+A0oghKTlpbYM=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-24-34a1cb1";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-24-34a1cb1";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-24-34a1cb1/${nightly.archive}";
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
