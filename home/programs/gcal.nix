{
  config,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.gcal
  ];

  programs.zsh = {
    shellAliases = {
      cal = "gcal -s 1";
    };
  };
}
