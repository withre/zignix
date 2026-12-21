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

  # Pin: 0.18.0-dev.1926+f34eb1057 (2026-12-21)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.1926+f34eb1057";
    sha256 = {
      x86_64-linux   = "sha256-kiG9DIjtu0+rKN1H7VASGUdnCKIwPquomYb60uhwOcA=";
      aarch64-linux  = "sha256-7vrK0JzWqtm3/zow7gfsoHajpccipkdDFdIXvxCJbWk=";
      x86_64-darwin  = "sha256-HtfRndn6Pr7G6+E4ODq+bwptzLClfq6zeTEYMcQROHM=";
      aarch64-darwin = "sha256-9e8fPX+vbLwe1KZ1hc+EO/IKx0FTkFWZc6x3ZmlQp84=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
