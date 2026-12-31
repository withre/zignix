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

  # Pin: 0.18.0-dev.2060+b37ec0cd4 (2026-12-31)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.2060+b37ec0cd4";
    sha256 = {
      x86_64-linux   = "sha256-h053ldhbDRLmoTb2y//8aC8qYaD9MagZg2Q5h8qTTeU=";
      aarch64-linux  = "sha256-ZFQZaMmnBRY5LuBtGRd00vIMzKBWF0BTsUSpgmXr1e4=";
      x86_64-darwin  = "sha256-Kj+jrWxp5929VokB/LEWwQj75puIyKcO9niLCfbL/lM=";
      aarch64-darwin = "sha256-2upvZ5agHgDC/SS3bDcleQeSTvOuHDBgkV2JqQe7N9E=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
