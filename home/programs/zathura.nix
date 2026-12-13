{
  lib,
  pkgs,
  ...
}:

{
  programs.zathura = {
    enable = true;

    package = pkgs.zathura;

    options = {
      n-completion-items = 10;
      font = lib.mkDefault "monospace normal 11";
      guioptions = "";
      adjust-open = "best-fit";
      database = "sqlite";
      incremental-search = true;
      scroll-step = 64;
      show-recent = 0;
      window-title-basename = true;
      window-title-home-tilde = true;
      window-title-page = true;
      statusbar-home-tilde = true;
      selection-clipboard = "clipboard";
      window-height = 3840;
      window-width = 2160;
    };

    mappings = {
      "[normal] <Left>" = "navigate previous";
      "[normal] <Right>" = "navigate next";
      "[fullscreen] <Left>" = "navigate previous";
      "[fullscreen] <Right>" = "navigate next";
      "[presentation] <Left>" = "navigate previous";
      "[presentation] <Right>" = "navigate next";
    };
  };

  home.file.".local/bin/zathura" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    executable = true;
    text = ''
      #!/bin/sh
      open -a zathura --args "$@"
    '';
  };
}
