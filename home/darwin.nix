{
  lib,
  pkgs,
  unstable,
  ...
}:

{

  home.packages = [
    pkgs.age
    pkgs.ansible
    pkgs.ant
    pkgs.ascii
    pkgs.asciinema
    pkgs.aspellWithDicts
    pkgs.atool
    pkgs.bmon
    pkgs.brave
    pkgs.bzip2
    pkgs.ccache
    pkgs.checkbashisms
    pkgs.cloc
    pkgs.colordiff
    pkgs.cookiecutter
    pkgs.cuetools
    pkgs.devenv
    pkgs.diff-pdf
    pkgs.ditaa
    pkgs.doitlive
    pkgs.dos2unix
    pkgs.fd
    pkgs.ffmpeg
    pkgs.flac
    pkgs.fzf
    pkgs.gcal
    pkgs.gh
    pkgs.ghostscript
    pkgs.git-extras
    pkgs.git-when-merged
    pkgs.gitFull
    pkgs.gnu-wrapped.awk
    pkgs.gnu-wrapped.coreutils
    pkgs.gnu-wrapped.diffutils
    pkgs.gnu-wrapped.findutils
    pkgs.gnu-wrapped.grep
    pkgs.gnu-wrapped.make
    pkgs.gnu-wrapped.man-db
    pkgs.gnu-wrapped.sed
    pkgs.gnu-wrapped.tar
    pkgs.gnupg
    pkgs.gnuplot
    pkgs.google-chrome
    pkgs.gopass
    pkgs.gradle
    pkgs.gradle-completion
    pkgs.graphviz
    pkgs.gzip
    pkgs.harper
    pkgs.hledger
    pkgs.htop
    pkgs.httpie
    pkgs.hyperfine
    pkgs.imagemagick
    pkgs.intellij-idea
    pkgs.iperf
    pkgs.jq
    pkgs.ledger
    pkgs.less
    pkgs.lftp
    pkgs.libfaketime
    pkgs.libqalculate
    pkgs.lzip
    pkgs.maven
    pkgs.mediainfo
    pkgs.meson
    pkgs.mkvtoolnix
    pkgs.mpd
    pkgs.mpv
    pkgs.mr
    pkgs.mypy
    pkgs.ncdu
    pkgs.ncmpcpp
    pkgs.ninja
    pkgs.niv
    pkgs.nix-tree
    pkgs.nix-update
    pkgs.nix-zsh-completions
    pkgs.nixfmt
    pkgs.nixpkgs-review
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
    pkgs.python3
    pkgs.python3Packages.ipython
    pkgs.python3Packages.pipx
    pkgs.qpdf
    pkgs.ranger
    pkgs.rar
    pkgs.rename
    pkgs.ripgrep
    pkgs.rsync
    pkgs.ruff
    pkgs.sc-im
    pkgs.sd
    pkgs.shellcheck
    pkgs.shntool
    pkgs.sigil
    pkgs.srm
    pkgs.stgit
    pkgs.stockfish
    pkgs.stow
    pkgs.texlive-minimal
    pkgs.tig
    pkgs.tmux
    pkgs.transmission_4
    pkgs.tree
    pkgs.universal-ctags
    pkgs.unzip
    pkgs.uv
    pkgs.w3m
    pkgs.wdiff
    pkgs.wget
    pkgs.wgetpaste
    pkgs.xz
    pkgs.yacreader
    pkgs.yt-dlp
    pkgs.zathura
    pkgs.zip
    pkgs.zsh-completions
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
    pkgs.cdargs
    pkgs.git-diff-image
    pkgs.git-shift
    pkgs.ran
    pkgs.ripme
  ];

  # Aspell
  home = {
    file.".config/aspell/aspell.conf".text = ''
      data-dir ${pkgs.aspellWithDicts}/lib/aspell
      personal .local/share/aspell/<lang>.pws
      repl .local/share/aspell/<lang>.prepl
    '';

    activation = {
      create-aspell-data-dir = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        mkdir -p ~/.local/share/aspell
      '';
    };
  };

  # Direnv
  programs.direnv = {
    enable = true;
    nix-direnv = {
      enable = true;
      package = pkgs.nix-direnv;
    };
  };

  # Git
  home.file.".local/bin/diff-highlight" = {
    source = "${pkgs.git}/share/git/contrib/diff-highlight/diff-highlight";
  };
  home.file.".local/bin/git-jump" = {
    source = "${pkgs.git}/share/git/contrib/git-jump/git-jump";
  };

  # GnuPG
  home.activation = {
    # Need to kill gpg-agent from previous generation
    kill-gpg-agent = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      if /usr/bin/pgrep -x gpg-agent; then
          /usr/bin/pkill -x gpg-agent
      fi
    '';
  };

  # Shell
  home.file.".hushlogin" = {
    text = "";
  };

  home.preferXdgDirectories = true;

  home.stateVersion = "26.11";
}
