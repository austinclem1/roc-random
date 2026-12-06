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
              archive = "roc_nightly-linux_x86_64-2026-12-06-c26ff89.tar.gz";
              hash = "sha256-iooZ2YCiAw7gj/1KfnD+QbnvECDk0KpMufqtu54ECvw=";
              directory = "roc_nightly-linux_x86_64-2026-12-06-c26ff89";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-06-c26ff89.tar.gz";
              hash = "sha256-fim2oFc61lj3kGn1rBZFUsClZmgmBsE2oWppFOBzyHE=";
              directory = "roc_nightly-linux_arm64-2026-12-06-c26ff89";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-06-c26ff89.tar.gz";
              hash = "sha256-iOKRpOR+Og2n+ONXz/Gs6PXuCUGcg8oB+p00dnv6bE0=";
              directory = "roc_nightly-macos_x86_64-2026-12-06-c26ff89";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-06-c26ff89.tar.gz";
              hash = "sha256-eUst7qxBIHXNPKjv4k2+WtKnGunKurmyvqANHeST5jY=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-06-c26ff89";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-06-c26ff89";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-06-c26ff89/${nightly.archive}";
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
