{ config, inputs, lib, pkgs, ... }:
let
  p = (import ./palette.nix).inkCream;
in {
  imports = [ inputs.gazelle.homeModules.gazelle ];

  home.packages = [
    inputs.gazelle.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  programs.gazelle = {
    enable = true;
    settings.theme = "user-theme";
  };

  xdg.configFile."gazelle/theme.toml" = lib.mkIf (config.kuan.look == "classic") {
    text = ''
      [colors.primary]
      foreground = "${p.bright}"
      background = "${p.base}"
      [colors.normal]
      red = "${p.yellow}"
      yellow = "${p.yellow}"
    '';
  };
}
