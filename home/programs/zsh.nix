{
  config,
  lib,
  pkgs,
  ...
}:

let
  gnuPrefix = if pkgs.stdenv.hostPlatform.isDarwin then "g" else "";
in
{
  programs.zsh = {
    enable = true;

    dotDir = config.home.homeDirectory;

    setOptions = [
      "NO_AUTO_CD"
      "AUTO_PUSHD"
      "PUSHD_IGNORE_DUPS"
      "PUSHD_MINUS"
      "PUSHD_SILENT"
      "PUSHD_TO_HOME"

      # Completion
      "ALWAYS_TO_END"
      "AUTO_LIST"
      "AUTO_MENU"
      "AUTO_PARAM_SLASH"
      "COMPLETE_IN_WORD"
      "NO_LIST_AMBIGUOUS"
      "LIST_PACKED"
      "NO_LIST_ROWS_FIRST"
      "LIST_TYPES"
      "NO_MENU_COMPLETE"
      "PATH_DIRS"

      # Expansion and globbing
      "NO_CASE_GLOB"
      "NO_EXTENDED_GLOB"
      "GLOB_COMPLETE"
      "MARK_DIRS"
      "NO_NOMATCH"
      "NUMERIC_GLOB_SORT"
      "RC_QUOTES"

      # History
      "BANG_HIST"
      "NO_HIST_NO_FUNCTIONS"
      "HIST_NO_STORE"
      "HIST_REDUCE_BLANKS"
      "HIST_VERIFY"
      "NO_INC_APPEND_HISTORY"

      # Input/Output
      # NO_CLOBBER
      "NO_CORRECT"
      "NO_CORRECT_ALL"
      "NO_FLOW_CONTROL"
      "HASH_CMDS"
      "INTERACTIVE_COMMENTS"
      "PRINT_EIGHT_BIT"
      "RM_STAR_SILENT"
      "NO_RM_STAR_WAIT"
      "SHORT_LOOPS"

      # Job control
      "AUTO_RESUME"
      "NO_BG_NICE"
      "CHECK_JOBS"
      # NO_HUP
      "LONG_LIST_JOBS"
      "NOTIFY"

      # Prompting
      "PROMPT_SUBST"

      # Zle
      "NO_BEEP"
    ];

    history = {
      append = true;
      expireDuplicatesFirst = true;
      extended = true;
      findNoDups = true;
      ignoreAllDups = true;
      ignoreDups = true;
      ignorePatterns = [ "?" "??" "forget" "vim" "tig" "htop" "sg" ":*" "cd *" "export *" ];
      ignoreSpace = true;
      path = "${config.xdg.stateHome}/zsh/history";
      save = 10000;
      saveNoDups = true;
      share = true;
      size = 10000;
    };

    defaultKeymap = "emacs";

    shellAliases =
      lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        # The "ls" function provides "gls"
        ls = "ls --literal --color=auto -v";
        dir = "ls --literal --color=auto -v";
        vdir = "ls --literal --color=auto -v";
      }
      // {
        esrc = "vim ~/.zshrc";
        eshs = "vim -c 'normal G$' $HISTFILE";
        crontab = "crontab -i";
      };

    localVariables = {
      DIRSTACKSIZE = 15;
    };

    initContent = lib.mkMerge [
      (lib.mkOrder 525 ''
        autoload -Uz run-help
        (( ''${+aliases[run-help]} )) && unalias run-help
        alias help=run-help
      '')

      (lib.mkOrder 535 ''
        bindkey "\e[5~" beginning-of-history # PageUp
        bindkey "\e[6~" end-of-history # PageDown
        bindkey "\e[2~" quoted-insert # Ins
        bindkey "\e[3~" delete-char # Del

        bindkey "\e[1~" beginning-of-line # Home
        bindkey "\e[4~" end-of-line # End
        bindkey "\e[H" beginning-of-line # Home
        bindkey "\e[F" end-of-line # End

        bindkey "\e[1;5D" emacs-backward-word
        bindkey "\e[1;5C" emacs-forward-word

        # Only past commands beginning with the current input would have been shown
        bindkey "^P" history-search-backward
        bindkey "^N" history-search-forward
        bindkey "\e[A" history-search-backward
        bindkey "\e[B" history-search-forward
      '')

      (lib.mkOrder 545 ''
        # time command output as bash output
        TIMEFMT=$'\nreal\t%*E\nuser\t%*U\nsys\t%*S'

        # Make the behavior of M-b and M-f to jump over each word separated by a '/'
        # (more like bash)
        WORDCHARS="*?_-.[]~&;!#$%^(){}<>"

        # Don't remove space before pipe
        ZLE_REMOVE_SUFFIX_CHARS=$' \t\n;&'
      '')

      (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
        lib.mkOrder 940 ''
          function() {
              local gnu_cmds cmd

              gnu_cmds=(
                  # Coreutils
                  '[' 'b2sum' 'base32' 'base64' 'basename' 'basenc' 'cat' 'chcon' 'chgrp'
                  'chmod' 'chown' 'chroot' 'cksum' 'comm' 'cp' 'csplit' 'cut'
                  'date' 'dd' 'df' 'dir' 'dircolors' 'dirname' 'du' 'echo' 'env' 'expand' 'expr'
                  'factor' 'false' 'fmt' 'fold' 'groups' 'head' 'hostid' 'id' 'install' 'join'
                  'kill' 'link' 'ln' 'logname' 'ls' 'md5sum' 'mkdir' 'mkfifo'
                  'mknod' 'mktemp' 'mv' 'nice' 'nl' 'nohup' 'nproc' 'numfmt' 'od'
                  'paste' 'pathchk' 'pinky' 'pr' 'printenv' 'printf' 'ptx' 'pwd'
                  'readlink' 'realpath' 'rm' 'rmdir' 'runcon'
                  'seq' 'sha1sum' 'sha224sum' 'sha256sum' 'sha384sum' 'sha512sum' 'shred' 'shuf'
                  'sleep' 'sort' 'split' 'stat' 'stdbuf' 'stty' 'sum' 'sync' 'tac' 'tail'
                  'tee' 'test' 'timeout' 'touch' 'tr' 'true' 'truncate' 'tsort' 'tty'
                  'uname' 'unexpand' 'uniq' 'unlink' 'users' 'vdir'
                  'wc' 'who' 'whoami' 'yes'

                  # Findutils
                  'find' 'xargs'

                  # Diffutil (see also custom 'diff' function)
                  'cmp' 'diff3' 'sdiff'

                  # Miscellaneous
                  'awk' 'grep' 'make' 'sed' 'tar'
              )

              for cmd in "''${gnu_cmds[@]}"; do
                  if  (( ! $+builtins[$cmd] )); then
                      eval "function $cmd { ${gnuPrefix}$cmd \"\$@\" }"
                  fi
              done
          }
        ''
      ))

      (lib.mkOrder 1500 ''
        autoload -Uz add-zsh-hook

        # Terminal title
        _set_term_title() {
            emulate -L zsh
            setopt prompt_subst

            # if $2 is unset use $1 as default
            # if it is set and empty, leave it as is
            : ''${2=$1}

            print -Pn "\e]2;$2:q\a"  # set window name
            print -Pn "\e]1;$1:q\a"  # set tab name
        }

        _update_term_title() {
            # alert
            if (( SECONDS - _start_time >= 5 )) ; then
                print -n '\a'
            fi

            # terminal title
            _set_term_title "%~"
        }

        _update_term_title_cmd() {
            _start_time=$SECONDS

            # from oh-my-zsh
            emulate -L zsh
            setopt extended_glob
            local cmd=''${1[(wr)^(*=*|-*)]:gs/%/%%}
            local line="''${2:gs/%/%%}"
            _set_term_title "''${cmd}" "%100>...>''${line}%<<"
        }

        add-zsh-hook precmd _update_term_title
        add-zsh-hook preexec _update_term_title_cmd

        # VCS support
        autoload -Uz vcs_info

        zstyle ':vcs_info:*' stagedstr "%F{green}▪"
        zstyle ':vcs_info:*' unstagedstr "%F{red}▪"
        zstyle ':vcs_info:*' enable git
        zstyle ':vcs_info:*' check-for-changes true
        zstyle ':vcs_info:*' use-simple true

        _vcs_info() {
            local vcs_status
            local vcs_untracked

            # Workaround for slow first promp on tmux for big repos,
            # even with ZSH_VCS_INFO_NO_UNTRACKED set by direnv.
            # The direnv hook runs after the precmd, so without this check
            # the first prompt when creating new windows/panes would run git status
            # and take some time.
            if [[ -n ''${_ZSH_AFTER_FIRST_PROMPT} ]]; then
                if [[ -z ''${ZSH_VCS_INFO_NO_UNTRACKED} ]]; then
                    if git status --porcelain 2> /dev/null | ${gnuPrefix}grep -q '^??'; then
                        vcs_untracked="%F{blue}▪"
                    fi
                fi
            else
                _ZSH_AFTER_FIRST_PROMPT=1
            fi

            vcs_status="%c%u''${vcs_untracked}%F{yellow}"

            zstyle ':vcs_info:*' formats \
                "%F{yellow}(%b''${vcs_status})%f "
            zstyle ':vcs_info:*' actionformats \
                "%F{yellow}(%b''${vcs_status}%f|%F{yellow}%a)%f "

            vcs_info 2> /dev/null
        }

        add-zsh-hook precmd _vcs_info

        # Development environments
        _env_info() {
            local venv
            if [[ -n ''${IN_NIX_SHELL} ]]; then
                venv=nix-shell
            elif [[ -n ''${VIRTUAL_ENV} ]]; then
                venv=''${VIRTUAL_ENV%%/.direnv/*}
                venv=''${venv##*/}
            elif [[ -n ''${CONDA_PREFIX} ]]; then
                venv=''${CONDA_PREFIX##*/}
            fi
            if [[ -n ''${DIRENV_DIR} && -z ''${ZSH_NO_DIRENV_PROMPT} ]]; then
                venv="%F{magenta}(''${venv:-direnv})%f"
            else
                venv=''${venv:+(''${venv})}
            fi
            _env_info_msg=''${venv:+''${venv} }
        }

        add-zsh-hook precmd _env_info

        # Set prompt
        function() {
            local user_color="%F{green}"
            local bg_jobs_color="%F{cyan}"

            if [[ ''${UID} == 0 ]]; then
                user_color="%F{cyan}"
                bg_jobs_color="%F{green}"
            fi

            local user_host="[''${user_color}%n%f@''${user_color}%m%f]"
            if ps -p ''${PPID} | ${gnuPrefix}grep -q vim; then
                user_host="[''${user_color}VIM_SHELL%f]"
            elif ps -p ''${PPID} | ${gnuPrefix}grep -q ranger; then
                user_host="[''${user_color}RANGER_SHELL%f]"
            elif [[ -n "''${INSIDE_EMACS}" ]]; then
                user_host="[''${user_color}EMACS_SHELL%f]"
            fi

            local bg_jobs="%(1j.''${bg_jobs_color}[%j].)"
            local env_info="\''${_env_info_msg}"
            local current_dir='%F{red}%40<...<%~%<<%f'
            local vcs="\''${vcs_info_msg_0_}"
            local ret_code="%(?..%F{magenta}ϯ%? %f)"

            RPROMPT=
            PROMPT="┌─ ''${user_host}''${bg_jobs} ''${env_info}''${current_dir}
        └──── ''${vcs}''${ret_code}%# "
        }
      '')
    ];

    completionInit =
      let
        cache_path = "${config.xdg.cacheHome}/zsh";
        cache_file = "${cache_path}/zcompdump";
      in
      ''
        # Load and initialize the completion system ignoring insecure directories with a
        # cache time of 20 hours, so it should almost always regenerate the first time a
        # shell is opened each day.
        autoload -Uz compinit
        _comp_cache_recent_files=( "${cache_file}"(Nmh-20) )
        skip_global_compinit=1
        if (( $#_comp_cache_recent_files )); then
            compinit -d "${cache_file}" -C
        else
            mkdir -p "${cache_path}"
            rm -f "${cache_file}"
            compinit -d "${cache_file}" -i
        fi
        unset _comp_cache_recent_files

        # use caching to make completion for commands such as dpkg and apt usable
        zstyle ':completion::complete:*' use-cache on
        zstyle ':completion::complete:*' cache-path "${cache_path}"

        # case-insensitive (all), partial-word, and then substring completion
        zstyle ':completion:*' matcher-list 'm:{[:lower:]}={[:upper:]}' 'm:{[:upper:]}={[:lower:]}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
        # case-sensitive for command names (?)
        zstyle ':completion::*:-command-:*' matcher-list 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'

        # Group matches and describe.
        zstyle ':completion:*' format '%F{magenta}>> completing %d%f'
        zstyle ':completion:*' group-name '''
        zstyle ':completion:*' list-prompt '%SAt %p: Hit TAB for more, or the character to insert%s'
        zstyle ':completion:*' menu select=long
        zstyle ':completion:*' select-prompt '%SScrolling active: current selection at %p%s'
        zstyle ':completion:*' special-dirs true
        zstyle ':completion:*' verbose yes
        zstyle ':completion:*:descriptions' format '%F{yellow}>> completing %d%f'
        zstyle ':completion:*:messages' format '%F{yellow}>> %d%f'
        zstyle ':completion:*:warnings' format '%F{red}>> no matches found%f'

        zstyle ':completion:*:matches' group 'yes'
        zstyle ':completion:*:options' description 'yes'
        zstyle ':completion:*:options' auto-description '%d'

        # Fuzzy match mistyped completions.
        # zstyle ':completion:*' completer _oldlist _expand _force_rehash _complete _match
        zstyle ':completion:*' completer _force_rehash _complete _match
        # zstyle ':completion:*' completer _complete _match _approximate
        zstyle ':completion:*:match:*' original only
        zstyle ':completion:*:approximate:*' max-errors 1 numeric

        # Don't complete unavailable commands.
        zstyle ':completion:*:functions' ignored-patterns '_*'

        # Environment Variables
        zstyle ':completion::*:(-command-|export):*' fake-parameters ''${''${''${_comps[(I)-value-*]#*,}%%,*}:#-*-}

        # Directories
        zstyle ':completion:*:default' list-colors ''${(s.:.)LS_COLORS}
        zstyle ':completion:*:*:cd:*' tag-order local-directories directory-stack path-directories
        # zstyle ':completion:*:*:cd:*:directory-stack' menu yes select
        zstyle ':completion:*:-tilde-:*' group-order named-directories path-directories users expand
        zstyle ':completion:*' squeeze-slashes true

        # Commands
        zstyle ':completion:*:*:less:*' ignored-patterns \
            '*.(class|o|os|a|so|dylib|pyc|hi|gch)' \
            '*.(dvi|pdf|ps|eps|jpg|png|webp|cbr|cbz|mp3|mp4|mkv|webm)' \
            '*.(tar.(gz|bz2)|tgz|zip|rar|root)'
        zstyle ':completion:*:*:*vim:*' ignored-patterns \
            '*.(class|o|os|a|so|dylib|pyc|hi|gch)' \
            '*.(aux|bbl|blg|fig|idx|ind|lof|lot|out|spl|toc)' \
            '*.(epub|mobi)' \
            '*.(dvi|pdf|ps|eps|jpg|png|webp|cbr|cbz|mp3|mp4|mkv|webm)' \
            '*.(tar.(gz|bz2)|tgz|zip|rar|root)'
        zstyle ':completion:*:*:*vim:*' files '*(-.)'
        # zstyle ':completion:*:*:*vim:*' file-patterns '*(.):plain-files' '*(-/):directories' '%p:globbed-files'

        zstyle ':completion:*:complete:sc-im:*' file-patterns \
            '*(D-/):local-directories:"local directory" *.sc(D-^/):sc-files:"SC files"'

        # Ignore multiple entries.
        zstyle ':completion:*:(rm|kill|diff):*' ignore-line other
        zstyle ':completion:*:rm:*' file-patterns '*:all-files'

        # Kill
        zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;91'
        zstyle ':completion:*:*:kill:*:processes' command 'ps -u ''${USER} -o pid,%cpu,time,command'
        zstyle ':completion:*:*:kill:*' menu yes select
        zstyle ':completion:*:*:kill:*' force-list always
        zstyle ':completion:*:*:kill:*' insert-ids single

        # Man
        zstyle ':completion:*:manuals' separate-sections true
        zstyle ':completion:*:manuals.(^1*)' insert-sections true

        # force rehash when command not found
        _force_rehash() {
            (( CURRENT == 1 )) && rehash
            return 1    # Because we did not really complete anything
        }
      '';

    siteFunctions = {
      diff = ''
        if [ -t 1 ]; then
            local works_with_git=true
            for arg in "$@"; do
                if [[ -d $arg || -h $arg || -p $arg ]]; then
                    works_with_git=false
                    break
                fi
            done
            if test $works_with_git = true && command -v git >/dev/null 2>&1; then
                command git diff --no-index --no-ext-diff --color=auto "$@"
            elif command -v colordiff >/dev/null 2>&1; then
                command ${gnuPrefix}diff --unified "$@" | command colordiff --difftype diffu | less -RFX
            else
                command ${gnuPrefix}diff --unified "$@" | less -RFX
            fi
        else
            command ${gnuPrefix}diff --unified "$@"
        fi
      '';

      forget = ''
        tail -1 "$HISTFILE"
        read "response?Are you sure? [y/N] "
        if [[ $response =~ ^([yY][eE][sS]|[yY])$ ]]; then
            sed -i '$d' "$HISTFILE"
        fi
      '';

      psgrep =
        let
          pgrep_opt = if pkgs.stdenv.hostPlatform.isDarwin then "-if" else "-f";
        in
        ''
          local opt
          if [ "x$1" = "x-w" ]; then
              shift
              opt=upww
          else
              opt=up
          fi
          command ps $opt $(pgrep ${pgrep_opt} -- "$@") 2>&-
        '';

      remote-diff = ''
        if [[ $# -eq 2 ]]; then
            command vimdiff "$2" "scp://$1/~/$2"
        else
            echo "Usage: remote-diff <host> <path>"
            return 1
        fi
      '';
    };

    profileExtra = "";

    logoutExtra = ''
      [ "$PS1" ] && clear
    '';
  };

  home.packages = [
    pkgs.zsh-completions
    pkgs.nix-zsh-completions
  ];
}
