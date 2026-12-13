{
  pkgs,
  ...
}:

{
  programs.readline = {
    enable = true;
    includeSystemConfig = false;
    variables = {
      bell-style = "none";
      colored-stats = true;
      completion-ignore-case = true;
      enable-bracketed-paste = true;
      mark-symlinked-directories = true;
      show-all-if-ambiguous = true;
      show-all-if-unmodified = true;
    };
    bindings = {
      "\\C-p" = "history-search-backward";
      "\\C-n" = "history-search-forward";
      "\\e[1;5D" = "backward-word";
      "\\e[1;5C" = "forward-word";
    };
  };
}
