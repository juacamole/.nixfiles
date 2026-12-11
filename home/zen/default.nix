{ config, lib, ... }:
let
  profile = config.kuan.zenProfile;
  dir = ".config/zen/${profile}";
in {
  options.kuan.zenProfile = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    example = "abcd1234.Default Profile";
    description = ''
      Zen's profile directory under ~/.config/zen (`Path=` in profiles.ini).
      userChrome.css, userContent.css and user.js go there.
    '';
  };

  config = lib.mkIf (profile != null) {
    home.file."${dir}/chrome/userChrome.css".source = ./userChrome.css;
    home.file."${dir}/chrome/userContent.css".source = ./userContent.css;

    home.file."${dir}/user.js".text = ''
      user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
      user_pref("zen.view.window.scheme", 2);
      user_pref("browser.theme.toolbar-theme", 2);
      user_pref("browser.theme.content-theme", 2);
      user_pref("ui.prefersReducedMotion", 1);
      user_pref("zen.watermark.enabled", false);
    '';
  };
}
