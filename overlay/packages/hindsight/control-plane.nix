{
  lib,
  stdenvNoCC,
  src,
  makeWrapper,
  nodejs,
}:
stdenvNoCC.mkDerivation {
  pname = "hindsight-control-plane";
  inherit (src) version src;

  nativeBuildInputs = [ makeWrapper ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/hindsight-control-plane
    cp -r ./. $out/lib/hindsight-control-plane/

    makeWrapper ${nodejs}/bin/node $out/bin/hindsight-control-plane \
      --add-flags $out/lib/hindsight-control-plane/bin/cli.js \
      --prefix PATH : ${lib.makeBinPath [ nodejs ]} \
      --set-default NODE_ENV production

    runHook postInstall
  '';

  meta = {
    description = "Web UI for Hindsight";
    homepage = "https://github.com/vectorize-io/hindsight";
    license = lib.licenses.mit;
    mainProgram = "hindsight-control-plane";
    platforms = [ "x86_64-linux" ];
  };
}
