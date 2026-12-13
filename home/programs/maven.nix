{
  config,
  pkgs,
  ...
}:

{
  home.sessionVariables = {
    MAVEN_ARGS = "--settings ${config.xdg.configHome}/maven/settings.xml";
    MAVEN_OPTS = "-Dmaven.repo.local=${config.xdg.cacheHome}/maven/repository";
  };
}
