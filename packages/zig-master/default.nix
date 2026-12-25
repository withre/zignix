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

  # Pin: 0.18.0-dev.2015+515fccac4 (2026-12-25)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.2015+515fccac4";
    sha256 = {
      x86_64-linux   = "sha256-LkVzosXzRPTDKjumFIjboSaq9sLhsXi57Y57ATcLpeo=";
      aarch64-linux  = "sha256-Gzytm7MeuPv7ai8yxrA2kDEkhT1gNtZh70XW1bBwwns=";
      x86_64-darwin  = "sha256-OQ3qlk7OGzRlakqsQ2a1FBA5nXviUgzzbCtjL9lbVPI=";
      aarch64-darwin = "sha256-uFUkWhAgyFJNnZXqtLh4Tp9pP2VP8ObOyGLM/CPuUfc=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
