{ pkgs, system, ... }:

###========================================
##   Pinned master snapshot
#==========================================
#
# A worked example of `lib.fromBuild`. Demonstrates how downstream
# consumers can pin a specific nightly without forking zignix. To
# bump:
#
#   1. Pick a version from https://ziglang.org/download/index.json
#      (`.master.version`).
#   2. Convert the matching `<arch>-<os>.shasum` to a Nix sha256.
#   3. Run `nix build .#zig-master` to verify.
#
# This package is intentionally minimal — the project's API surface is
# `lib.fromBuild` etc., not this attribute.

let
  zignixLib = import ../../lib/default.nix {
    inherit system pkgs;
    inherit (pkgs) lib;
  };

  # Pin: 0.18.0-dev.1452+1261d08ff (2026-12-09)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.1452+1261d08ff";
    sha256 = {
      x86_64-linux   = "sha256-IkB5z40sAqcMSnj0Qk24S0JdBX8abCvILes4fyWYOr8=";
      aarch64-linux  = "sha256-U7OQYCTdTbpW/QYFi4Eenkeu/sx5NNP1ap3mNFx0mM4=";
      x86_64-darwin  = "sha256-79o0ZFmQOApA4jxI4lgmgpmaa3dpTs/ifaBcyTChKOs=";
      aarch64-darwin = "sha256-kjj0G+Q3zt+cGFk1Kap5xFofgNtIg2TpK/+FhwJK6xE=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
