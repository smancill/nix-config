{
  config,
  pkgs,
  ...
}:

{
  programs.qalculate = {
    enable = true;
  };

  programs.zsh = {
    shellAliases = {
      q = "qalc";
    };
  };
}
