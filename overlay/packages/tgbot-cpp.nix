{
  stdenv,
  src,
  cmake,
  pkg-config,
  boost,
  openssl,
  zlib,
  curl,
  nlohmann_json,
}:
stdenv.mkDerivation rec {
  name = "tgbot-cpp";
  inherit src;
  nativeBuildInputs = [
    cmake
    pkg-config
  ];
  buildInputs = [
    boost
    openssl
    zlib
    curl
    nlohmann_json
  ];
  propagatedBuildInputs = buildInputs;
}
