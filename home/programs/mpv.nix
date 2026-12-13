{
  pkgs,
  ...
}:

{
  programs.mpv = {
    enable = true;

    config = {
      autofit-larger = "2560x1600";
      hidpi-window-scale = true;
      msg-module = true;
      msg-color = true;
      cursor-autohide-fs-only = true;
      cursor-autohide = 1000;
      force-seekable = true;

      hwdec = "auto";

      ao = "coreaudio";
      audio-display = false;
      audio-file-auto = "fuzzy";
      volume = 100;

      osd-level = 1;
      osd-duration = 2500;

      slang = "en,eng,es,spa";
      alang = "ja,jp,jpn,en,eng,es,spa";

      sub-ass-force-margins = false;
      sub-auto = "fuzzy";
      sub-codepage = "latin1";
      sub-file-paths = "sub:Sub:subs:Subs";
      sub-fix-timing = false;
      sub-margin-y = 36;
      sub-font-size = 38;
      sub-spacing = 0.5;
      sub-use-margins = false;
      demuxer-mkv-subtitle-preroll = true;
      embeddedfonts = true;

      screenshot-format = "png";
      screenshot-png-compression = 8;
      screenshot-png-filter = 5;
      screenshot-template = "~/Desktop/%F (%P) %n";

      ytdl-format = "bestvideo[height<=?1080][fps<=?30]+bestaudio/best";
    };

    profiles = {
      hq = {
        profile = "opengl-hq";
        deband = false;
      };

      hq-arch-wiki = {
        profile = "gpu-hq";
        scale = "ewa_lanczossharp";
        cscale = "ewa_lanczossharp";
      };

      "60fps" = {
        scale = "bilinear";
        cscale = "bilinear";
      };
    };
  };

  programs.zsh = {
    shellAliases = {
      m = "mpv";
    };
  };
}
