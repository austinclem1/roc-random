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
              archive = "roc_nightly-linux_x86_64-2026-12-14-4c927cf.tar.gz";
              hash = "sha256-rM4Zz7qQ71AG7jhErPKOzwTWcHUv/Ni9A4XVxh+L5D0=";
              directory = "roc_nightly-linux_x86_64-2026-12-14-4c927cf";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-14-4c927cf.tar.gz";
              hash = "sha256-h/doWs8FGdkC+xKDcFbjkVOnk98P3MCtY+OxSpMuqRk=";
              directory = "roc_nightly-linux_arm64-2026-12-14-4c927cf";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-14-4c927cf.tar.gz";
              hash = "sha256-r6Jt90ufcz98j5oMBBxRsHlkDzcDE+W3dhbZaIqakGU=";
              directory = "roc_nightly-macos_x86_64-2026-12-14-4c927cf";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-14-4c927cf.tar.gz";
              hash = "sha256-k7dtf3kNu455iF3l+9HWDaF2Dob6ZeprVYx2D7U17cg=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-14-4c927cf";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-14-4c927cf";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-14-4c927cf/${nightly.archive}";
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
