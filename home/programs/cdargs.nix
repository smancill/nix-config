{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.cdargs
  ];

  programs.zsh = {
    initContent = ''
      source ${pkgs.cdargs}/share/cdargs/cdargs-bash.sh
    '';
  };
}
