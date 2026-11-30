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

  # Pin: 0.18.0-dev.1343+917888f26 (2026-11-30)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.1343+917888f26";
    sha256 = {
      x86_64-linux   = "sha256-bMrD9Nr5RE76Wprc7NLVq7pXCI+CRLBtBMkBsbE7cKk=";
      aarch64-linux  = "sha256-0bsrBAl6IkQB/P3MnlNJNAAsSsWpadC8y7NQHzLJz9Y=";
      x86_64-darwin  = "sha256-e+5HEcW/Yz/cw3ErFjIZ24IjfnTTR+Nz3idL33ublBw=";
      aarch64-darwin = "sha256-nnCOdeVTw7jzsN841pMFKQjPqp+RYY0AUYeheWkScOM=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
