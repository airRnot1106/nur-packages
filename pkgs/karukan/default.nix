{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  aws-lc,
  pkg-config,
  oniguruma,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "karukan";
  version = "0.1.0-unstable-2026-11-21";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "togatoga";
    repo = "karukan";
    rev = "2f0a00a1802538b668e11b49760d4a97f717b637";
    hash = "sha256-Qkubj92MZM7EfoWJKg0mCCrPDxNWkjz/YYsEa7Fs6JY=";
  };

  cargoHash = "sha256-ZsO9FZ2GotgsoB9Nb9mSqZzGCIkfc3tX5XUWv5rqzFg=";

  cargoBuildFlags = [
    "--package"
    "karukan-cli"
  ];

  nativeBuildInputs = [
    cmake
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    oniguruma
  ];

  dontUseCmakeConfigure = true;

  env.KARUKAN_VERSION = finalAttrs.version;

  doCheck = false;

  meta = {
    description = "Neural kana-kanji conversion engine and server for Japanese input";
    homepage = "https://github.com/togatoga/karukan";
    license = with lib.licenses; [
      mit
      asl20
    ];
    mainProgram = "karukan-server";
  };
})
