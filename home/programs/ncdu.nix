{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.ncdu
  ];

  programs.zsh = {
    shellAliases = {
      ncdu = "NO_COLOR=1 ncdu";
    };
  };

  xdg.configFile."ncdu/config".text = ''
    --shared-column off
  '';
}
