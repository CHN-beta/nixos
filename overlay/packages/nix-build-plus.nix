{
  lib,
  rustPlatform,
  pkg-config,
  sqlite,
  src,
}:
rustPlatform.buildRustPackage {
  pname = "nix-build-plus";
  version = "0.1.0";
  inherit src;
  cargoLock.lockFile = "${src}/Cargo.lock";

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [ sqlite ];

  meta = {
    description = "Enhanced Nix derivation builder TUI with substituter probing, big-parallel profiles, cgroup v2 CPU limits, and dynamic target management";
    homepage = "https://github.com/CHN-beta/nix-build-plus";
    mainProgram = "nix-build-plus";
    platforms = lib.platforms.linux;
  };
}
