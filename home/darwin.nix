{
  lib,
  pkgs,
  unstable,
  ...
}:

{
  imports = [
    ./config/common.nix
    ./programs/asciinema.nix
    ./programs/aspell.nix
    ./programs/atool.nix
    ./programs/bash.nix
    ./programs/bmon.nix
    ./programs/ccache.nix
    ./programs/cdargs.nix
    ./programs/colordiff.nix
    ./programs/dircolors.nix
    ./programs/direnv.nix
    ./programs/faketime.nix
    ./programs/fd.nix
    ./programs/fzf.nix
    ./programs/gcal.nix
    ./programs/gh.nix
    ./programs/ghostty.nix
    ./programs/git.nix
    ./programs/gnupg.nix
    ./programs/gopass.nix
    ./programs/gradle.nix
    ./programs/gzip.nix
    ./programs/ipython.nix
    ./programs/jq.nix
    ./programs/ledger.nix
    ./programs/less.nix
    ./programs/lftp.nix
    ./programs/man.nix
    ./programs/mpd.nix
    ./programs/mpv.nix
    ./programs/ncdu.nix
    ./programs/ncmpcpp.nix
    ./programs/nix.nix
    ./programs/pipx.nix
    ./programs/python-dev.nix
    ./programs/python-dev.nix
    ./programs/python.nix
    ./programs/qalculate.nix
    ./programs/ranger.nix
    ./programs/readline.nix
    ./programs/ripgrep.nix
    ./programs/stgit.nix
    ./programs/texlive.nix
    ./programs/tig.nix
    ./programs/tmux.nix
    ./programs/wget.nix
    ./programs/zathura.nix
    ./programs/zsh.nix
  ];

  home.packages = [
    pkgs.age
    pkgs.ansible
    pkgs.ant
    pkgs.ascii
    pkgs.brave
    pkgs.bzip2
    pkgs.checkbashisms
    pkgs.cloc
    pkgs.cookiecutter
    pkgs.cuetools
    pkgs.devenv
    pkgs.diff-pdf
    pkgs.ditaa
    pkgs.doitlive
    pkgs.dos2unix
    pkgs.ffmpeg
    pkgs.flac
    pkgs.ghostscript
    pkgs.git-extras
    pkgs.gnu-wrapped.awk
    pkgs.gnu-wrapped.coreutils
    pkgs.gnu-wrapped.diffutils
    pkgs.gnu-wrapped.findutils
    pkgs.gnu-wrapped.grep
    pkgs.gnu-wrapped.make
    pkgs.gnu-wrapped.man-db
    pkgs.gnu-wrapped.sed
    pkgs.gnu-wrapped.tar
    pkgs.gnuplot
    pkgs.google-chrome
    pkgs.graphviz
    pkgs.harper
    pkgs.hledger
    pkgs.htop
    pkgs.httpie
    pkgs.hyperfine
    pkgs.imagemagick
    pkgs.intellij-idea
    pkgs.iperf
    pkgs.lzip
    pkgs.maven
    pkgs.mediainfo
    pkgs.meson
    pkgs.mkvtoolnix
    pkgs.mr
    pkgs.ninja
    pkgs.niv
    pkgs.nmap
    pkgs.openssh
    pkgs.p7zip
    pkgs.pandoc
    pkgs.parallel
    pkgs.patchutils
    pkgs.pdftk
    pkgs.perlPackages.ImageExifTool
    pkgs.pkgdiff
    pkgs.plantuml
    pkgs.pngquant
    pkgs.proton-vpn
    pkgs.pstree
    pkgs.pv
    pkgs.qpdf
    pkgs.rar
    pkgs.rename
    pkgs.rsync
    pkgs.sc-im
    pkgs.sd
    pkgs.shellcheck
    pkgs.shntool
    pkgs.sigil
    pkgs.srm
    pkgs.stockfish
    pkgs.stow
    pkgs.transmission_4
    pkgs.tree
    pkgs.universal-ctags
    pkgs.unzip
    pkgs.w3m
    pkgs.wdiff
    pkgs.wgetpaste
    pkgs.xz
    pkgs.yacreader
    pkgs.yt-dlp
    pkgs.zip
    pkgs.zstd
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
    pkgs.iterm2
    pkgs.alt-tab-macos
    pkgs.pinentry_mac
    pkgs.syncthing-macos
    pkgs.the-unarchiver
    pkgs.xquartz
  ]
  ++ [
    unstable.neovim
    unstable.tinymist
    unstable.typst
    unstable.vim
  ]
  ++ [
    pkgs.git-diff-image
    pkgs.ran
    pkgs.ripme
  ];

  # Shell
  home.file.".hushlogin" = {
    text = "";
  };

  home.preferXdgDirectories = true;

  home.sessionPath = lib.mkBefore [ "$HOME/bin" "$HOME/.local/bin" ];

  home.sessionVariables = {
    COLORFGBG = "15;0";
    COPYFILE_DISABLE = 1;
  };

  home.stateVersion = "26.11";

  xdg.enable = true;
}
