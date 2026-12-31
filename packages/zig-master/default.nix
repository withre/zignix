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

  # Pin: 0.18.0-dev.2051+779ca78e4 (2026-12-31)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.2051+779ca78e4";
    sha256 = {
      x86_64-linux   = "sha256-OZlrj5UuJnI6W/Yu8U25WHLQ50QSKko/gv0gg7ttoyA=";
      aarch64-linux  = "sha256-l1H3k6c8Zz/LznTpWOoucIsToBcd7Gm112L8gVwq3Jg=";
      x86_64-darwin  = "sha256-Rq6OnGs3vDYjRiVlu+qlta4kgqv47qjP+tFNg9jXno0=";
      aarch64-darwin = "sha256-16wc0EWfb/IC0UsTdRyCpPQJ+AG9Lz964vw9l+3VS6c=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
