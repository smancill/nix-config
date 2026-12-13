{
  config,
  pkgs,
  ...
}:

{
  programs.gh = {
    enable = true;

    settings = {
      git_protocol = "https";

      aliases = {
        co = "pr checkout";
      };
    };

    hosts = {
      "github.com" = {
        user = config.home.username;
      };
    };
  };
}
