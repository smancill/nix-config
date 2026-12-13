{
  config,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.mypy
    pkgs.ruff
    pkgs.uv
  ];

  home.sessionVariables = {
    MYPY_CACHE_DIR = "${config.xdg.cacheHome}/mypy";
    RUFF_CACHE_DIR = "${config.xdg.cacheHome}/ruff";
    UV_CACHE_DIR = "${config.xdg.cacheHome}/uv";
  };
}
