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
              archive = "roc_nightly-linux_x86_64-2026-12-22-a966966.tar.gz";
              hash = "sha256-WHfz4TMm1oA4JXkRF7gHsqEm9bJBUr1O+HaK353INQ0=";
              directory = "roc_nightly-linux_x86_64-2026-12-22-a966966";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-22-a966966.tar.gz";
              hash = "sha256-un0jAbIAbs8zRhGq7WO/EEY9AQJz0tDZYE7DiGMXtDY=";
              directory = "roc_nightly-linux_arm64-2026-12-22-a966966";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-22-a966966.tar.gz";
              hash = "sha256-PQA/IAM1S1eIFSj9+w0UjisIEHjzRNm3l7fo217d570=";
              directory = "roc_nightly-macos_x86_64-2026-12-22-a966966";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-22-a966966.tar.gz";
              hash = "sha256-3yLcQsmsIGe8IfqZKqdcBJJ61OqP6oB7IXX6r2hACss=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-22-a966966";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-22-a966966";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-22-a966966/${nightly.archive}";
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
