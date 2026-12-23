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
              archive = "roc_nightly-linux_x86_64-2026-12-23-679ee0b.tar.gz";
              hash = "sha256-bOAhUjD2xxV629woTdV0dlg9YxQZ3KgyM2vpmIvPX+0=";
              directory = "roc_nightly-linux_x86_64-2026-12-23-679ee0b";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-23-679ee0b.tar.gz";
              hash = "sha256-iP6dfYRrScocsIioqtZzhhJu/iZhv0r636UtJfspuxE=";
              directory = "roc_nightly-linux_arm64-2026-12-23-679ee0b";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-23-679ee0b.tar.gz";
              hash = "sha256-/Ub7Ar8TDUCmvDdeORIRAv0zSgzD2AMdSg4WoeRU92c=";
              directory = "roc_nightly-macos_x86_64-2026-12-23-679ee0b";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-23-679ee0b.tar.gz";
              hash = "sha256-yN4thnVeARaRTIyvFzs/QRYxKtyF2A69vDcL5FswC3w=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-23-679ee0b";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-23-679ee0b";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-23-679ee0b/${nightly.archive}";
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
