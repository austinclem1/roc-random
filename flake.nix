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
              archive = "roc_nightly-linux_x86_64-2026-12-11-af5c961.tar.gz";
              hash = "sha256-gcRpDHfP4AhoHEncDo1oE6cYP09Sj/i0G7Lp2C6UhOw=";
              directory = "roc_nightly-linux_x86_64-2026-12-11-af5c961";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-11-af5c961.tar.gz";
              hash = "sha256-liNEi48sKrgNlPPjhmB980CXabnNQX1RcZ2rRYz3T6Y=";
              directory = "roc_nightly-linux_arm64-2026-12-11-af5c961";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-11-af5c961.tar.gz";
              hash = "sha256-CIyMoYxNtcfGinYvU3Hkc/DF79fYDi0sdEg+qO+kjj0=";
              directory = "roc_nightly-macos_x86_64-2026-12-11-af5c961";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-11-af5c961.tar.gz";
              hash = "sha256-kR9CUoToecUtV6W4U0A39Eoi8BzsEBXv8q3QS423J4w=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-11-af5c961";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-11-af5c961";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-11-af5c961/${nightly.archive}";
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
