{
  lib,
  pkgs,
  ...
}:

{
  programs.ghostty = {
    enable = true;

    package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;

    enableBashIntegration = false;
    enableZshIntegration = false;

    settings =
      lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        font-family = lib.mkDefault "SF Mono";
        font-size = lib.mkDefault 12;
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        font-family = lib.mkDefault "Noto Sans Mono";
        font-size = lib.mkDefault 10;
      }
      // {
        theme = lib.mkDefault "iTerm2 Tango Dark";
        background = "#000000";
        foreground = "#ffffff";
        copy-on-select = "clipboard";
        mouse-hide-while-typing = true;
        cursor-style-blink = false;
        shell-integration = "detect";
        shell-integration-features = "no-cursor,sudo,title";
        bell-features = "attention,no-title";
        quit-after-last-window-closed = true;
        window-new-tab-position = "end";
        scrollback-limit = 10000000;
        auto-update = "off";
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        macos-titlebar-style = "tabs";
        macos-titlebar-proxy-icon = "hidden";
        macos-window-shadow = false;
        macos-icon = "custom-style";
        macos-icon-ghost-color = "white";
        macos-icon-screen-color = "black";
        macos-option-as-alt = "left";
      }
      // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        window-decoration = "server";
      };
  };
}
