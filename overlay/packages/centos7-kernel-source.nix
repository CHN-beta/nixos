{ stdenvNoCC, src, cpio, rpm }:

stdenvNoCC.mkDerivation {
  name = "linux-${src.version}.tar.xz";
  inherit (src) version src;

  nativeBuildInputs = [ cpio rpm ];

  unpackPhase = "true";

  buildPhase = ''
    rpm2cpio $src | cpio -idmv linux-3.10.0-1127.el7.tar.xz
  '';

  installPhase = ''
    cp linux-3.10.0-1127.el7.tar.xz $out
  '';

  outputHashMode = "flat";
  outputHashAlgo = "sha256";
  outputHash = "sha256-FqAMSJLSMnSF8LrbT7omnVV9HqPL7z1CtsYh2a1CjNk=";
}
