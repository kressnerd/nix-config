# Default overlay aggregator for the nix-config repository
# This file combines all individual overlays into a single overlay function
#
# Usage in flake.nix:
#   nixpkgs.overlays = [ (import ./overlays) ];
#
# Individual overlays should be placed in subdirectories and imported here
final: prev:
{
  # Import all overlay modules
  # Each overlay should export a function that takes final/prev and returns an attrset

  # Skip check phase: fish test gets SIGKILL'd on the remote builder (Killed: 9)
  direnv = prev.direnv.overrideAttrs (_old: {
    doCheck = false;
  });

  # Does not compile against LLVM 23: NixOS/nixpkgs#606829
  nixd =
    if prev.stdenv.hostPlatform.isDarwin then
      prev.nixd.override { llvmPackages = final.llvmPackages_21; }
    else
      prev.nixd;

  # macOS 27.3 permission model needs >= 0.22.2: nikitabobko/AeroSpace#2403
  aerospace =
    if prev.lib.versionOlder prev.aerospace.version "0.23.0-Beta" then
      prev.aerospace.overrideAttrs (_old: rec {
        version = "0.23.0-Beta";
        src = prev.fetchzip {
          url = "https://github.com/nikitabobko/AeroSpace/releases/download/v${version}/AeroSpace-v${version}.zip";
          hash = "sha256-4qrUipy0/Macwv6Pz3ByNPpT2m/kpl2kCj+QzeBvA44=";
        };
      })
    else
      prev.aerospace;

  # Does not compile with clang 23 on Darwin: NixOS/nixpkgs#607201
  gfxstream =
    if prev.stdenv.hostPlatform.isDarwin then
      prev.gfxstream.overrideAttrs (old: {
        postPatch = old.postPatch + ''
          substituteInPlace host/gl/glestranslator/EGL/MacNative.m \
            --replace-fail 'IOSurfaceRef* surface = (IOSurfaceRef*)iosurface;' 'IOSurfaceRef surface = (IOSurfaceRef)iosurface;'
        '';
      })
    else
      prev.gfxstream;
}
// (import ./vscode-extensions final prev)
// (import ./opencode final prev)
// (import ./maki final prev)
