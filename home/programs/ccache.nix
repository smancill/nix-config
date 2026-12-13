{
  config,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.ccache
  ];

  home.sessionVariables = {
    CCACHE_CONFIGPATH = "${config.xdg.configHome}/ccache/ccache.conf";
    CCACHE_DIR = "${config.xdg.cacheHome}/ccache";
  };

  xdg.configFile."ccache/ccache.conf".text = ''
    max_size = 5.0G
  '';
}
