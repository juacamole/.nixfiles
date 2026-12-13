{ pkgs, inputs, ... }:
let
  quire = pkgs.stdenv.mkDerivation {
    pname = "quire";
    version = "1.1.0";
    src = inputs.quire;
    makeFlags = [ "CC=${pkgs.stdenv.cc.targetPrefix}cc" ];
    installPhase = ''
      install -Dm755 quire $out/bin/quire
      install -Dm644 style/default.css $out/share/quire/style/default.css
    '';
    meta.mainProgram = "quire";
  };
in {
  home.packages = [
    quire
  ];
}
