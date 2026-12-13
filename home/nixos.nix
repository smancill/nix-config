{ lib, pkgs, unstable, ... }:

{
  imports = [
    ./config/common.nix
    ./programs/atool.nix
    ./programs/bash.nix
    ./programs/bmon.nix
    ./programs/cdargs.nix
    ./programs/dircolors.nix
    ./programs/direnv.nix
    ./programs/fd.nix
    ./programs/fzf.nix
    ./programs/gcal.nix
    ./programs/gh.nix
    ./programs/git.nix
    ./programs/gzip.nix
    ./programs/jq.nix
    ./programs/less.nix
    ./programs/man.nix
    ./programs/mpv.nix
    ./programs/ncdu.nix
    ./programs/nix.nix
    ./programs/python.nix
    ./programs/ranger.nix
    ./programs/readline.nix
    ./programs/ripgrep.nix
    ./programs/stgit.nix
    ./programs/tig.nix
    ./programs/tmux.nix
    ./programs/wget.nix
    ./programs/zathura.nix
    ./programs/zsh.nix
  ];
  home.packages = [
    pkgs.bzip2
    pkgs.curl
    pkgs.rar
    pkgs.rsync
    pkgs.stow
    pkgs.transmission_4-qt
    pkgs.unzip
    pkgs.xz
    pkgs.zip
    pkgs.zstd
  ] ++ [
    unstable.neovim
    unstable.vim
  ] ++ [
    pkgs.ran
  ];

  home.preferXdgDirectories = true;

  home.sessionPath = lib.mkBefore [ "$HOME/bin" "$HOME/.local/bin" ];

  home.sessionVariables = {
    COLORFGBG = "15;0";
  };

  home.stateVersion = "26.11";

  xdg.enable = true;
}
