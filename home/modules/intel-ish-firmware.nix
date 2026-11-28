
{ pkgs }:

pkgs.stdenvNoCC.mkDerivation {
  pname = "lenovo-intel-ish-firmware";
  version = "5.8.36.0";

  src = pkgs.fetchurl {
    url = "https://download.lenovo.com/consumer/mobiles/zzyo037fue80ujh0.exe";
   hash = "sha256-y90DzBwe4+B7m8Bs40W21cLKXWAWnAJlLRTxtifBBJ4=";
  };

  nativeBuildInputs = [
    pkgs.innoextract
  ];

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    mkdir -p extracted

    innoextract --extract --output-dir extracted "$src"

    install -Dm644 \
      "extracted/code\$GetExtractPath\$/Source/IshHeciExtensionTemplate/x64/FWImage/0003/ishS_MEU_aligned.bin" \
      "$out/lib/firmware/intel/ish/ish_lnlm.bin"

    runHook postInstall
  '';
}
