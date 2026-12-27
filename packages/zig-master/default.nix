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

  # Pin: 0.18.0-dev.2031+82a9aa7f7 (2026-12-27)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.2031+82a9aa7f7";
    sha256 = {
      x86_64-linux   = "sha256-cP6KGKA9ZfDkbK+SSxcr6CL1v6reFrQ7c55E0DLkjjc=";
      aarch64-linux  = "sha256-/3svN4si7+mw8xzRY0Y2/XX93ZvnXvL3emPZR9y1XVA=";
      x86_64-darwin  = "sha256-J9SjelskpXksRB/mogX9MCMVQrrzP4DPzUyIxtwzIy0=";
      aarch64-darwin = "sha256-UAAZo57O6lj4WSldV04zsoloMzoS8ls5Wx6agPWd1w8=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
