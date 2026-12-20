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

  # Pin: 0.18.0-dev.1873+bcde4971f (2026-12-20)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.1873+bcde4971f";
    sha256 = {
      x86_64-linux   = "sha256-6vH41JxX2b4W/xPA1pIl9U5yBiJ/V5ilFwNSnzf3as0=";
      aarch64-linux  = "sha256-1gXbmFyibgLrS6+C73dxEe9Y7vLPgJyX3JyVPiiJV2U=";
      x86_64-darwin  = "sha256-sdrnmvxazKE7gLzGiBaXUW7WxsjXetPmcD1kOgU0Rc8=";
      aarch64-darwin = "sha256-30VlXifpMlQU3ZLNByhMixj1hx29Onpo1xtqqedHX0w=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
