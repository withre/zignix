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

  # Pin: 0.18.0-dev.1345+048b3ec32 (2026-12-01)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.1345+048b3ec32";
    sha256 = {
      x86_64-linux   = "sha256-l5hw4bzVnZpNZy2IwAcndStOouVSlotwCRZcoHvZ+T8=";
      aarch64-linux  = "sha256-r5GPmJ7zmNX0lXwVWbqe1/HzEUnO5X5yi/BsKgAoUu8=";
      x86_64-darwin  = "sha256-Fvow1kNBwS+c5G8jgPioGYNfDNUuU2Hsvg9gBqpap3k=";
      aarch64-darwin = "sha256-40Dae4cVT5y9z7bEgynr/OeZSTosL4e628NVxa4Xox4=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
