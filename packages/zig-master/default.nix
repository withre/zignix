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

  # Pin: 0.18.0-dev.2038+a539e62dd (2026-12-30)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.2038+a539e62dd";
    sha256 = {
      x86_64-linux   = "sha256-ni+hPQauGz2LlrvTX9tWubysVU07DfqoLFMF7eLgnk4=";
      aarch64-linux  = "sha256-rxHlBMjHDIvwOz2iw6Rxng1BDW4tIrH57nCmmEuu25s=";
      x86_64-darwin  = "sha256-RFgV59f6M3F92wR5G+rhKTPQhYyrJ5HXRdCSiTyPDoE=";
      aarch64-darwin = "sha256-nmZwoXwkySCXmgJpkgUKdgCot77uPpmIVs91CLVAicg=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
