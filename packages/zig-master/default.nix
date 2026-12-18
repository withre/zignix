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

  # Pin: 0.18.0-dev.1831+81d360e8c (2026-12-18)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.1831+81d360e8c";
    sha256 = {
      x86_64-linux   = "sha256-hYBCkdpvJ/i98wE+PEEfuRlBUJLHiloJEPdWywLHqQ4=";
      aarch64-linux  = "sha256-cI3SrO/0vfhNYcickyNq88LMUMIeviULXsk3s4eEDOY=";
      x86_64-darwin  = "sha256-h8GLpZciTgED9MFulbuNiSL5v7KouaqfsPmLcYxDNBQ=";
      aarch64-darwin = "sha256-FfslWf07kcCyXB0Z3MMXIoBrV13nFliWmC/2iT554AY=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
