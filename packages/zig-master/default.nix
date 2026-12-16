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

  # Pin: 0.18.0-dev.1825+77d07efe4 (2026-12-16)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.1825+77d07efe4";
    sha256 = {
      x86_64-linux   = "sha256-DCIZoJUKmrggfj/YTphG52x2bDN569Mpoud+DDw+2X0=";
      aarch64-linux  = "sha256-SqJDk0KZ5Sot6r6DCtTYyoUURygs0rVpu0uOT60bVns=";
      x86_64-darwin  = "sha256-L+q0pcxh38bP8Mtk8SXL65xJ7a27rgGR/YhHQf9daRs=";
      aarch64-darwin = "sha256-+rm7fwyGI+v+Pdl+A/99icaCGfDhSlpzp8vSH2WCkOM=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
