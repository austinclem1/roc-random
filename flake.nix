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
              archive = "roc_nightly-linux_x86_64-2026-12-20-01b1412.tar.gz";
              hash = "sha256-UbBADLw5QPG5wz7OzizdfAdlD7/fBD5mIorbMdYrNuE=";
              directory = "roc_nightly-linux_x86_64-2026-12-20-01b1412";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2026-12-20-01b1412.tar.gz";
              hash = "sha256-MTSF15mYh3mbFGgL8+TF2qtrX0TgwvVNh/qL/2oeT1I=";
              directory = "roc_nightly-linux_arm64-2026-12-20-01b1412";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2026-12-20-01b1412.tar.gz";
              hash = "sha256-RQDN8SQy3BUMAL9CY4qAzbjsr3X27Ss2vnuOSBN9Vik=";
              directory = "roc_nightly-macos_x86_64-2026-12-20-01b1412";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2026-12-20-01b1412.tar.gz";
              hash = "sha256-mnzyMLo5WiA7mUq/vteVNBiLc/LE91OmyTA8hhSnFls=";
              directory = "roc_nightly-macos_apple_silicon-2026-12-20-01b1412";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2026-12-20-01b1412";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2026-12-20-01b1412/${nightly.archive}";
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
