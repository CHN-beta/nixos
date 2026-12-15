{
  lib,
  rustPlatform,
  versionCheckHook,
}:

rustPlatform.buildRustPackage {
  pname = "motd";
  version = "0.1.0";
  src = lib.cleanSource ./.;
  cargoLock.lockFile = ./Cargo.lock;
  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  doInstallCheck = true;
  meta = with lib; {
    description = "System and Slurm cluster MOTD generator with rainbow banner support";
    license = licenses.mit;
    mainProgram = "motd";
    maintainers = [ ];
  };
}
