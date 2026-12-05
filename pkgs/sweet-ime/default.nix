{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fetchurl,
  makeWrapper,
  unzip,
  curl,
}:

let
  # Pins follow upstream nix/package.nix.
  mozc = fetchFromGitHub {
    owner = "google";
    repo = "mozc";
    rev = "1527a4cd1217cec4611cd4bc8d46f8c66ea79e6a";
    sparseCheckout = [ "src/data/dictionary_oss" ];
    hash = "sha256-mVCR2y4YQSpYNOk1NQxl/HVGD5vMqNx1fDG2lIOJpqg=";
  };
  sudachiVersion = "20261015";
  sudachiLexicons =
    lib.mapAttrsToList
      (
        name: hash:
        fetchurl {
          inherit hash;
          url = "https://sudachi.s3.ap-northeast-1.amazonaws.com/sudachidict-raw/v1/${sudachiVersion}/${name}.zip";
        }
      )
      {
        small_lex = "sha256-mBt4zcUyzgWLNMds2azTyabHccwM5SjX3pJCSyEXISU=";
        core_lex = "sha256-6awGIi8M5AGg/vmxKeYek9WeP/OVobA39JiWLuW4rYs=";
        notcore_lex = "sha256-FgctdavmoEiUeqy87P4atlogCWWp8d23zqs2Y0j6IfI=";
      };
in
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "sweet-ime";
  version = "1.5.0";

  src = fetchFromGitHub {
    owner = "frost-1256";
    repo = "sweet-ime";
    tag = "v${finalAttrs.version}";
    hash = "sha256-Degd2bdYO3QNq2PNI33rXhwUKkJWiVfo5QTVjv1xjaE=";
  };

  cargoHash = "sha256-9fv5TGq3NgQAo2R6tfnzS6dDZ5FNKp7tDIrDDTx0sO0=";

  cargoBuildFlags = [
    "-p"
    "sweet-server"
    "-p"
    "sweet-dictc"
    "-p"
    "sweet-zenz"
  ];

  nativeBuildInputs = [
    makeWrapper
    unzip
  ];

  doCheck = false;

  postInstall = ''
    sudachi_dir="$NIX_BUILD_TOP/sudachidict"
    mkdir -p "$sudachi_dir"
    for zip in ${lib.escapeShellArgs (map toString sudachiLexicons)}; do
      unzip -q "$zip" -d "$sudachi_dir"
    done
    "$out/bin/sweet-dictc" ${mozc}/src/data/dictionary_oss system.dict "$sudachi_dir"
    install -Dm644 system.dict "$out/share/sweet-ime/system.dict"

    install -Dm755 scripts/get-zenz.sh "$out/share/sweet-ime/get-zenz.sh"
    wrapProgram "$out/share/sweet-ime/get-zenz.sh" \
      --prefix PATH : ${lib.makeBinPath [ curl ]}

    install -Dm644 LICENSE "$out/share/sweet-ime/licenses/sweet-ime.txt"
    for f in english-words sudachidict gemoji emoji-data lucide wayland-protocols; do
      install -Dm644 "assets/licenses/$f.txt" "$out/share/sweet-ime/licenses/$f.txt"
    done
    install -Dm644 ${mozc}/src/data/dictionary_oss/README.txt "$out/share/sweet-ime/licenses/dictionary-oss.txt"
  ''
  # sweet-server looks for ../share/sweet-ime/system.dict next to its binary only on Linux.
  + lib.optionalString stdenv.hostPlatform.isDarwin ''
    wrapProgram "$out/bin/sweet-server" \
      --suffix XDG_DATA_DIRS : "$out/share"
  '';

  meta = {
    description = "Conversion server and tools of Sweet IME, a Japanese input method with a dictionary lattice";
    homepage = "https://github.com/frost-1256/sweet-ime";
    license = lib.licenses.mit;
    mainProgram = "sweet-server";
  };
})
