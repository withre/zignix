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

  # Pin: 0.18.0-dev.2074+2d4270e79 (2027-01-01)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.2074+2d4270e79";
    sha256 = {
      x86_64-linux   = "sha256-BPDsi6i642VQoUWlagmwKu5yTcmrvplDkZ3xK4Gey50=";
      aarch64-linux  = "sha256-RlhOEhJ8eGqWVHCgz+nrDV/+y52z1L9gCLPvRHi6LnM=";
      x86_64-darwin  = "sha256-7FknSwd1wz1NfN29dmrb0WoGQ/IUGBF2uThX+Cwea28=";
      aarch64-darwin = "sha256-WntwA7n+gY6dsuhATE3KM0CgVPiNpZ1yWpNe0AHoKow=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
