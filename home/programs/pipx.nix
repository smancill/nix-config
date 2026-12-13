{
  config,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.python3Packages.pipx
  ];

  home.sessionVariables = {
    PIPX_HOME = "${config.xdg.dataHome}/pipx";
  };
}
