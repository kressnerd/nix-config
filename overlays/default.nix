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
