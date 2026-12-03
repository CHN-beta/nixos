{
  src,
  buildPythonPackage,
  poetry-core,
  numpy,
  h5py,
  pandas,
  ase,
  plotly,
  kaleido,
  ipython,
  scipy,
  nglview,
}:
buildPythonPackage {
  name = "py4vasp";
  pyproject = true;
  inherit src;
  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'kaleido = ">=0.2.1,<0.2.1.post1 || >0.2.1.post1"' 'kaleido = ">=0.2.1,!=0.2.1.post1"'
  '';
  build-system = [ poetry-core ];
  dependencies = [
    numpy
    h5py
    pandas
    ase
    plotly
    kaleido
    ipython
    scipy
    nglview
  ];
}
