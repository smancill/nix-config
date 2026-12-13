{
  config,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.gzip
  ];

  programs.zsh = {
    shellAliases = {
      gunzip = "gunzip --keep";
    };
  };
}
