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

  # Pin: 0.18.0-dev.1708+99ab0934a (2026-12-12)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.1708+99ab0934a";
    sha256 = {
      x86_64-linux   = "sha256-DgxUELv0vcAdtT0+SMIIniVZJ0NLjzrt0i2TZ1Xb+Xk=";
      aarch64-linux  = "sha256-xPccBb5BeGJ+j6xl0zK1pofQ2ketQAUMN+RYKTM7Ips=";
      x86_64-darwin  = "sha256-3KOQavw3lOKNfaBxyISrtUy7mMrPsxlIxPkEtcLA7kk=";
      aarch64-darwin = "sha256-BdPearUnv4YkrC73itnRZ8DiVSSXpwhEGJ+WyYiRLwE=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
