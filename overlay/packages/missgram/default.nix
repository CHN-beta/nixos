{
  lib,
  rustPlatform,
  versionCheckHook,
  cacert,
  pkg-config,
  aws-lc,
  sqlite,
}:

rustPlatform.buildRustPackage {
  pname = "missgram";
  version = "0.1.0";
  src = lib.cleanSource ./.;
  cargoLock.lockFile = ./Cargo.lock;
  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    aws-lc
    sqlite
  ];
  nativeInstallCheckInputs = [
    versionCheckHook
  ];
  nativeCheckInputs = [
    cacert
  ];
  doInstallCheck = true;
  meta = with lib; {
    description = "Misskey to Telegram forwarder bot";
    license = licenses.mit; # Or whichever license was applicable
    mainProgram = "missgram";
    maintainers = [ ];
  };
}
