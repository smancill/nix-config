{ lib, pkgs, unstable, ... }:

{
  home.packages = [
    pkgs.atool
    pkgs.bzip2
    pkgs.curl
    pkgs.fd
    pkgs.fzf
    pkgs.gcal
    pkgs.gh
    pkgs.gzip
    pkgs.jq
    pkgs.less
    pkgs.mpv
    pkgs.nixfmt
    pkgs.python3
    pkgs.rar
    pkgs.ripgrep
    pkgs.rsync
    pkgs.stow
    pkgs.tig
    pkgs.tmux
    pkgs.transmission_4-qt
    pkgs.tree
    pkgs.unzip
    pkgs.wget
    pkgs.xz
    pkgs.zip
    pkgs.zsh-completions
    pkgs.zstd
  ] ++ [
    unstable.neovim
    unstable.vim
  ] ++ [
    pkgs.ran
  ];

  # Direnv
  programs.direnv = {
    enable = true;
    nix-direnv = {
      enable = true;
      package = pkgs.nix-direnv;
    };
  };

  # Git
  home = {
    file.".local/bin/diff-highlight" = {
      source = "${pkgs.git}/share/git/contrib/diff-highlight/diff-highlight";
    };
    file.".local/bin/git-jump" = {
      source = "${pkgs.git}/share/git/contrib/git-jump/git-jump";
    };
  };

  home.preferXdgDirectories = true;

  home.stateVersion = "26.11";
}
