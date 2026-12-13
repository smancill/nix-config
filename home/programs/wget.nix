{
  config,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.wget
  ];

  home.sessionVariables = {
    WGETRC = "${config.xdg.configHome}/wget/wgetrc";
  };

  xdg.configFile."wget/wgetrc".text = ''
    hsts-file = ${config.xdg.cacheHome}/wget-hsts
  '';
}
