{
  lib,
  pkgs,
  ...
}:

{
  services.mpd = {
    enable = true;

    musicDirectory = "~/Music";

    extraConfig = lib.mkMerge [
      (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin ''
        audio_output {
          type "osx"
          name "MacBook Pro"
        }
      '')
    ];
  };

  launchd.agents.mpd = {
    config = {
      RunAtLoad = lib.mkForce false;
      KeepAlive = lib.mkForce false;
    };
  };
}
