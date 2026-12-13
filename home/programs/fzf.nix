{
  config,
  lib,
  pkgs,
  ...
}:

{
  programs.fzf = {
    enable = true;

    enableBashIntegration = false;
    enableZshIntegration = true;

    defaultCommand = lib.mkIf config.programs.fd.enable "fd --hidden --follow --exclude '.git'";

    changeDirWidget.zsh = {
      command = lib.mkIf config.programs.fd.enable "fd --type d --hidden --follow --exclude '.git'";
      options = [ "--select-1" "--exit-0" ];
    };

    fileWidget.zsh = {
      command = lib.mkIf config.programs.fd.enable "fd --type d --hidden --follow --exclude '.git'";
      options = [ "--select-1" "--exit-0" ];
    };
  };

  programs.zsh = {
    initContent = lib.mkOrder 911 ''
      if [[ $options[zle] = on ]]; then
          export FZF_COMPLETION_TRIGGER=""
          bindkey '^@' fzf-completion
          bindkey '^I' $fzf_default_completion
      fi
    '';
    siteFunctions = {
      _fzf_compgen_path = lib.mkIf config.programs.fd.enable ''
        fd --hidden --follow --exclude ".git" . "$1"
      '';
      _fzf_compgen_dir = lib.mkIf config.programs.fd.enable ''
        fd --type d --hidden --follow --exclude ".git" . "$1"
      '';
    };
  };
}
