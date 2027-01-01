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
              archive = "roc_nightly-linux_x86_64-2027-01-01-bbe0bc8.tar.gz";
              hash = "sha256-WvXbKD5kxr4ZA4r6HR9Jt2FjZp+AeRSxDot3soOCG5I=";
              directory = "roc_nightly-linux_x86_64-2027-01-01-bbe0bc8";
            };
            aarch64-linux = {
              archive = "roc_nightly-linux_arm64-2027-01-01-bbe0bc8.tar.gz";
              hash = "sha256-cPasqu4mxXRqANctYPXeaPSOrIRQQDnKTdhYv3Sh5Es=";
              directory = "roc_nightly-linux_arm64-2027-01-01-bbe0bc8";
            };
            x86_64-darwin = {
              archive = "roc_nightly-macos_x86_64-2027-01-01-bbe0bc8.tar.gz";
              hash = "sha256-ZA/UM8e4eQUDTNqCS42nzbiZMWbTIfTZxsaLYBxPhUE=";
              directory = "roc_nightly-macos_x86_64-2027-01-01-bbe0bc8";
            };
            aarch64-darwin = {
              archive = "roc_nightly-macos_apple_silicon-2027-01-01-bbe0bc8.tar.gz";
              hash = "sha256-j5DnBhggfZspkFnpNAqZHyXzJAVik7J6orCtEjwBTX0=";
              directory = "roc_nightly-macos_apple_silicon-2027-01-01-bbe0bc8";
            };
          }.${pkgs.stdenv.hostPlatform.system};

          roc-nightly = pkgs.stdenvNoCC.mkDerivation {
            pname = "roc-nightly";
            version = "2027-01-01-bbe0bc8";
            src = pkgs.fetchurl {
              url = "https://github.com/roc-lang/nightlies/releases/download/nightly-2027-01-01-bbe0bc8/${nightly.archive}";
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
