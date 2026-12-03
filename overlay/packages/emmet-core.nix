{
  src,
  lib,
  buildPythonPackage,
  hatchling,
  uv-dynamic-versioning,
  pymatgen,
  pydantic,
  pydantic-settings,
  pymatgen-io-validation,
  blake3,
  inflect,
  pubchempy,
  pybtex,
}:
buildPythonPackage rec {
  pname = "emmet-core";
  version = lib.removePrefix "v" src.tag;
  pyproject = true;
  inherit src;
  build-system = [
    hatchling
    uv-dynamic-versioning
  ];
  env.UV_DYNAMIC_VERSIONING_BYPASS = version;
  pythonRelaxDeps = [ "pymatgen-core" ];
  dependencies = [
    pymatgen
    pydantic
    pydantic-settings
    pymatgen-io-validation
    blake3
    inflect
    pubchempy
    pybtex
  ];
  pythonImportsCheck = [ "emmet.core" ];
  sourceRoot = "source/emmet-core";
}
