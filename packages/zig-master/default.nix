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

  # Pin: 0.18.0-dev.2087+e861c5192 (2027-01-02)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.2087+e861c5192";
    sha256 = {
      x86_64-linux   = "sha256-kvfzk35LWG/EkN2AauMC3iqzwFlVqBuf+8O/J1iW7vA=";
      aarch64-linux  = "sha256-4/osi13M1mVMGyKJQb+nbEGUn0DwIGWHGNgqlhoFZXc=";
      x86_64-darwin  = "sha256-tc55yiF1OaBBPixmaX6W2PjlCJwzj4uCA3vrozx3JG8=";
      aarch64-darwin = "sha256-q78AjXzFI6SMPDyqdPt6BhDOWK7FenumpG2n2hbur7E=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
