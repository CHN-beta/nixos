{
  lib,
  rustPlatform,
  src,
  makeWrapper,
  grim,
  wtype,
  wl-clipboard,
  libnotify,
  fontconfig,
}:
rustPlatform.buildRustPackage {
  inherit (src)
    pname
    version
    src
    cargoHash
    ;

  nativeBuildInputs = [ makeWrapper ];

  doCheck = false;

  postFixup = ''
    wrapProgram $out/bin/computer-use-linux \
      --prefix PATH : "$out/bin:${
        lib.makeBinPath [
          grim
          wtype
          wl-clipboard
          libnotify
          fontconfig
        ]
      }"
  '';

  meta = {
    description = "Native Linux desktop control over MCP and CLI with AT-SPI accessibility trees, screenshots, window targeting, and input synthesis";
    homepage = "https://github.com/agent-sh/computer-use-linux";
    license = lib.licenses.mit;
    mainProgram = "computer-use-linux";
    platforms = lib.platforms.linux;
  };
}
