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

  # Pin: 0.18.0-dev.1399+c621b773a (2026-12-04)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.1399+c621b773a";
    sha256 = {
      x86_64-linux   = "sha256-YKaN/7MMiTpiGCIg4ITMawav5SCQxJIrqfOaliWtu1I=";
      aarch64-linux  = "sha256-OqV96wxWxnVuH04J47vS74txS1IIV1O/71iVNYkgj+0=";
      x86_64-darwin  = "sha256-WI/fwafVzEU2neJ8PsRaU0oVmNTERdDtodT5gHNYjyQ=";
      aarch64-darwin = "sha256-oLTCrl4EhEVj8FtLGqGgM5JwT8LhxxmuqP53T28IVAk=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
