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
  version = "0.1.0-unstable-2026-12-06";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "togatoga";
    repo = "karukan";
    rev = "9e98d966d2481d2aefe9910416ce78778462fca6";
    hash = "sha256-fZHr2hObJ2me73jcXFvBYaJLE4Kbu7wmahFBJMvs2Fg=";
  };

  cargoHash = "sha256-Wz/RO6wm9mjcyjPaUrFFXFj2DVqa1+D0qU04ih1xAMo=";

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
