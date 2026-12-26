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

  # Pin: 0.18.0-dev.2026+93ba569b8 (2026-12-26)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.2026+93ba569b8";
    sha256 = {
      x86_64-linux   = "sha256-JhAp0jufz6nY9fat2shLNSfnbFOfLlUprQAdQrDwJ6s=";
      aarch64-linux  = "sha256-aEFUiacHGKgc8YMPAirRKsBUA5EaKMYxvprf3ARENBc=";
      x86_64-darwin  = "sha256-wYgKbKz1TbzMZ+uR7eGSpe38uw7KqMO9hWyOgkg7WlM=";
      aarch64-darwin = "sha256-bp5LwgqyaA6NM0ZYqmQeuhSYxRha26hG9kx0fKOsMco=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
