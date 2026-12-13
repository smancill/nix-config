{
  config,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.python3Packages.ipython
  ];

  home.sessionVariables = {
    IPYTHONDIR = "${config.xdg.configHome}/ipython";
  };
}
