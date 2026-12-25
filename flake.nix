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
              archive = "roc_nightly-linux_x86_64-2026-12-25-a513fe5.tar.gz";
              hash = "sha256-BkWpO012aXr3XjXqjnnuIDiCK/1XrM2qwtXHgJQhp+0=";
              directory = "roc_nightly-linux_x86_64-2026-12-25-a513fe5";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-25-a513fe5.tar.gz";
              hash = "sha256-DMXKhhOlPumBVgB+Q/o1Mzp0mThZjVsZwERvf1eZXk4=";
              directory = "roc_nightly-linux_arm64-2026-12-25-a513fe5";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-25-a513fe5.tar.gz";
              hash = "sha256-VchLh7i9Jos43S5HklWp4/CN2yRtdkCpbrgWdbwag1A=";
              directory = "roc_nightly-macos_x86_64-2026-12-25-a513fe5";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-25-a513fe5.tar.gz";
              hash = "sha256-OR59DT4KMARMjbg3/+2XDcr6JxA1kSk7xPrfv6gfIl4=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-25-a513fe5";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-25-a513fe5";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-25-a513fe5/${nightly.archive}";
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
