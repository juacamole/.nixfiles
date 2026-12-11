{ config, inputs, pkgs, ... }: {
  imports = [ inputs.gazelle.homeModules.gazelle ];

  home.packages = [
    inputs.gazelle.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  programs.gazelle = {
    enable = true;
    settings.theme = "user-theme";
  };

  kuan.theme.files."gazelle.toml" = p: ''
    [colors.primary]
    foreground = "${p.bright}"
    background = "${p.base}"
    [colors.normal]
    red = "${p.accent}"
    yellow = "${p.accent}"
  '';

  xdg.configFile."gazelle/theme.toml".source =
    config.lib.file.mkOutOfStoreSymlink "${config.kuan.theme.stateDir}/current/gazelle.toml";
}
