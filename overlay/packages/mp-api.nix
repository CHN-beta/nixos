{
  src,
  lib,
  buildPythonPackage,
  hatchling,
  uv-dynamic-versioning,
  pymatgen,
  emmet-core,
  boto3,
  pyarrow,
  deltalake,
  orjson,
  rich,
}:
buildPythonPackage rec {
  pname = "mp-api";
  version = lib.removePrefix "v" src.tag;
  pyproject = true;
  inherit src;
  build-system = [
    hatchling
    uv-dynamic-versioning
  ];
  env.UV_DYNAMIC_VERSIONING_BYPASS = version;
  pythonRelaxDeps = [
    "pymatgen"
    "deltalake"
  ];
  dependencies = [
    pymatgen
    emmet-core
    boto3
    pyarrow
    deltalake
    orjson
    rich
  ];
  pythonImportsCheck = [ "mp_api" ];
}
