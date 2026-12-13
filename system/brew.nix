{ pkgs, lib, ... }:

{
  environment = {
    variables = {
      HOMEBREW_NO_AUTO_UPDATE = "1";
      HOMEBREW_NO_ANALYTICS = "1";
      HOMEBREW_NO_GITHUB_API = "1";
      HOMEBREW_MAKE_JOBS = "10";
    };
  };

  homebrew = {
    enable = true;

    brews = [ ];

    casks = [
      "balenaetcher"
      "chessx"
      "dropbox"
      "emacs-mac"
      "firefox"
      "handbrake-app"
      "jdownloader"
      "macvim-app"
      "megasync"
      "transmission"
      "tuxera-ntfs"
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isx86_64 [
    ]
    ++ lib.optionals pkgs.stdenv.hostPlatform.isAarch64 [
      "calibre"
      "docker-desktop"
      "ghostty"
      "podman-desktop"
    ]
    ++ [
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
