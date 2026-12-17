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

  # Pin: 0.18.0-dev.1829+2d368e17e (2026-12-17)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.1829+2d368e17e";
    sha256 = {
      x86_64-linux   = "sha256-p9daK/e51zYt5sO5I5Du14epRi9nxADc/q8BHa/ccGI=";
      aarch64-linux  = "sha256-8eqoIp63QbTacjX78T/Vkxk53KrEefFqUQVRXjfLo3c=";
      x86_64-darwin  = "sha256-YmhIZ8brQ6NIO385PC+upi2JI8eanmV/UvSrDfPwWjM=";
      aarch64-darwin = "sha256-ZfypcrRKujJ99/K5FkYiPx1b7NltsRkTK2ytKtamX2Y=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
