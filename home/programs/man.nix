{
  config,
  lib,
  pkgs,
  ...
}:

let
  wrapper = ''
    if [[ -t 1 ]]; then
        local width
        width=$(tput cols);
        [[ $width -gt ''${MANWIDTH:=78} ]] && width=$MANWIDTH
        MANWIDTH="$width" command man "$@"
    else
        command man "$@" | col -b
    fi
  '';
in
{
  programs.man = {
    enable = true;
    man-db = {
      enable = pkgs.stdenv.hostPlatform.isLinux;
    };
  };

  programs.zsh = {
    siteFunctions = {
      man = wrapper;

      vman = ''
        man "$@" | col -b | cat -s | vim -R \
            -c 'set filetype=man nomodified nomodifiable nonumber tabstop=8' \
            -c 'set foldmethod=indent foldnestmax=1 foldlevel=1' \
            -c 'map q :q<CR>' \
            -
      '';
    };

    completionInit = lib.mkAfter ''
      compdef _man vman
    '';
  };

  home.sessionVariables = {
    MANWIDTH = 78;
    MANPAGER = "less --ignore-case --squeeze-blank-lines";
  }
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    MANOPT = "--nh --nj";
  }
  // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    GROFF_TMAC_PATH = "${config.xdg.dataHome}/groff/tmac";
  };

  xdg.dataFile."groff/tmac/man.local" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    text = ''
      .\" disable hyphenation
      .nh
      .de hy
      ..
      .lf 1
      .\" disable justification
      .na
      .de ad
      ..
      .lf 1
    '';
  };
}
