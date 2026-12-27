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

  # Pin: 0.18.0-dev.2032+ce820ab09 (2026-12-27)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.2032+ce820ab09";
    sha256 = {
      x86_64-linux   = "sha256-mmv9kE0JaxX+mgkWmbgmRgvgSkevZZU/6BkLHK2S25E=";
      aarch64-linux  = "sha256-Zq8eb63fl4EWyK8AT6Pil0zY2ZuVlKmUZ6ZSj6sp2ZM=";
      x86_64-darwin  = "sha256-LvdtuLTIhrNuV0cp7vDd9GCvelwtIYMoSIDpmsD83NA=";
      aarch64-darwin = "sha256-6l4RbZ51xjcB/6i9kkCf4AMf4AbJ5Obfb6eF65+j3qY=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
