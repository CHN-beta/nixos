{
  lib,
  pkgs,
  python,
  src,
  uv2nix,
  pyproject-nix,
  pyproject-build-systems,
}:
let
  workspace = uv2nix.lib.workspace.loadWorkspace { workspaceRoot = src.src; };
  pythonSet = (pkgs.callPackage pyproject-nix.build.packages { inherit python; }).overrideScope (
    lib.composeManyExtensions [
      pyproject-build-systems.overlays.wheel
      (workspace.mkPyprojectOverlay { sourcePreference = "wheel"; })
    ]
  );
  venv = pythonSet.mkVirtualEnv "${src.pname}-${src.version}-venv" workspace.deps.default;
in
pkgs.symlinkJoin {
  name = "${src.pname}-${src.version}";
  paths = [ venv ];
  nativeBuildInputs = [ pkgs.makeWrapper ];
  postBuild = ''
    wrapProgram $out/bin/android-mcp \
      --suffix PATH : ${lib.makeBinPath [ pkgs.android-tools ]}
  '';
  meta = {
    description = "MCP server that lets an AI agent operate an Android device over ADB";
    homepage = "https://github.com/CursorTouch/Android-MCP";
    license = lib.licenses.mit;
    mainProgram = "android-mcp";
  };
}
