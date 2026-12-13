{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.colordiff
  ];

  xdg.configFile."colordiff/colordiffrc".text = ''
    banner=no
    color_patches=no
    diff_cmd=diffu
    plain=off
    newtext=darkgreen
    oldtext=darkred
    diffstuff=darkcyan
    cvsstuff=yellow
    difffile=off
  '';
}
