{
  config,
  lib,
  pkgs,
  ...
}:

{
  programs.bash = {
    enable = true;

    historyFile = "${config.xdg.stateHome}/bash/history";
    historyFileSize = 5000;
    historySize = 5000;
    historyControl = [
      "erasedups"
      "ignoredups"
    ];
    historyIgnore = [
      "?"
      "??"
      "[bf]g"
      "cd *"
      "clear"
      "export *"
      "forget"
      "history *"
      "history"
      "pwd"
      "tig"
      "vim"
    ];

    shellOptions = [
      "checkwinsize"
      "globstar"
      "histappend"
      "histverify"
    ];

    shellAliases = {
      esrc = "vim ~/.bashrc";
      eshs = "vim -c 'normal G$' $HISTFILE";
    };

    initExtra = lib.mkMerge [
      (lib.mkBefore ''
        stty werase undef
        bind '\C-w: backward-kill-word'
      '')

      (lib.mkOrder 1510 (
        let
          ansi = attr: ''\033[${lib.concatMapStringsSep ";" toString attr}m'';
          display = text: attr: ''\[${ansi attr}\]${text}\[${ansi [ ]}\]'';
          prompt = {
            base = attr: "${display "\\u" attr}@${display "\\h" attr}";
            path = attr: "${display "\\w" attr}";
          };
        in
        ''
          # set the prompt
          PS1="[${prompt.base [0 32]}] ${prompt.path [0 34]} \$ "
          if [[ $UID == 0 ]]; then
              PS1="[${prompt.base [0 36]}] ${prompt.path [0 33]} \$ "
          fi

          # put current directory on xterm title
          case $TERM in
              xterm*)
                  PS1="\[\033]0;\W\007\]$PS1"
              ;;
          esac
        ''
      ))
    ];

    logoutExtra = ''
      [ "$PS1" ] && clear
    '';
  };
}
