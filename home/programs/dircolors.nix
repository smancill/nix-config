{
  lib,
  pkgs,
  ...
}:

{
  programs.dircolors = {
    enable = true;
    enableBashIntegration = true;
    enableZshIntegration = true;
    settings = {
      ".root" = "01;91";
    };
  };
}
