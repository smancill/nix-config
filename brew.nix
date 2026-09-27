{ pkgs, lib, ... }:

{
  homebrew = {
    enable = true;

    brews = [ ];

    casks = [
      "alt-tab"
      "balenaetcher"
      "chessx"
      "cmake-app"
      "dropbox"
      "emacs-mac"
      "firefox"
      "google-chrome"
      "handbrake-app"
      "intellij-idea"
      "iterm2"
      "jdownloader"
      "macvim-app"
      "megasync"
      "mkvtoolnix-app"
      "sigil"
      "stolendata-mpv"
      "syncthing-app"
      "the-unarchiver"
      "transmission"
      "tuxera-ntfs"
      "xquartz"
      "yacreader"
    ] ++ lib.optionals pkgs.stdenv.hostPlatform.isx86_64 [
    ] ++ lib.optionals pkgs.stdenv.hostPlatform.isAarch64 [
      "calibre"
      "docker-desktop"
      "ghostty"
      "podman-desktop"
      "protonvpn"
    ] ++ [
      "omnissa-horizon-client"
      "zoom"
    ];

    global = {
      autoUpdate = false;
    };

    taps = [
      "railwaycat/emacsmacport"
    ];
  };
}
