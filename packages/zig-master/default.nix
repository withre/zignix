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

  # Pin: 0.18.0-dev.1936+475c4cee8 (2026-12-21)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.1936+475c4cee8";
    sha256 = {
      x86_64-linux   = "sha256-Fa2OBwNsZ8TGTGr7FJcFcOMRPAT9JU5iu3g3YQJFXfk=";
      aarch64-linux  = "sha256-9/kCzWhzhBhRtqTJAAiS1vareWIl/MmCnPTlvuDEGVs=";
      x86_64-darwin  = "sha256-Cg4Iicp+mViFYV+nCQtke+U1TA1trMEKfDqUHfiG0x8=";
      aarch64-darwin = "sha256-pbmTwmphjPoH/0QSw+jvt37QTEnfemAdOdx9/jP9F9U=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
