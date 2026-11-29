{
  fetchFromGitHub,
  python3Packages,
}:

let
  # fastmcp 3.x in nixpkgs 26.11 is broken with mcp >= 2; remove once nixpkgs updates to fastmcp 4.x
  pythonPackages = python3Packages.overrideScope (final: prev: { mcp = final.mcp_1; });
in
pythonPackages.buildPythonApplication rec {
  pname = "alex-mcp";
  version = "4.8.2";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "drAbreu";
    repo = "alex-mcp";
    rev = "v${version}";
    sha256 = "0j14l12arsasd31964pshpkgxzknbssrcyz4b1cgx7a6h8jl1jdf";
  };

  build-system = with pythonPackages; [
    setuptools
    wheel
  ];

  dependencies = with pythonPackages; [
    fastmcp
    httpx
    pydantic
    rich
    pyalex
    aiohttp
  ];

  doCheck = false;

  meta = {
    description = "MCP server for OpenAlex academic research API";
    homepage = "https://github.com/drAbreu/alex-mcp";
    mainProgram = "alex-mcp";
  };
}
