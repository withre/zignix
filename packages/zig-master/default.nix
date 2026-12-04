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

  # Pin: 0.18.0-dev.1385+f20d3fbca (2026-12-04)
  # Nix sha256 values converted from upstream shasums in:
  # https://ziglang.org/download/index.json
  pins = {
    version = "0.18.0-dev.1385+f20d3fbca";
    sha256 = {
      x86_64-linux   = "sha256-DzCcxCCewj0n2ldVoYfXfu6InDw46rnz4wki1x5JTDQ=";
      aarch64-linux  = "sha256-Ivy4p26SvDmltOYNNrPkqkakwlcWGshau5OuCP8F968=";
      x86_64-darwin  = "sha256-JrP1Q+7QJvce+0a5xmntC3wnhir2PlztZQ5LNJ9z8qA=";
      aarch64-darwin = "sha256-ztrcCJUpzYfzxSz6ausnIp+b9ixWdcdBZIfAwqkytO4=";
    };
  };
in
zignixLib.fromBuild {
  inherit (pins) version;
  sha256 = pins.sha256.${system} or (throw "zig-master: no pinned sha256 for ${system}");
}
