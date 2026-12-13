{
  pkgs,
  ...
}:

{
  programs.less = {
    enable = true;

    config = ''
      LESSHISTFILE = /dev/null
    '';

    options = {
      quit-if-one-screen = true;        # -F
      hilite-search = true;             # -g
      ignore-case = true;               # -i
      jump-target = ".5";               # -j
      RAW-CONTROL-CHARS = true;         # -R
      chop-long-lines = true;           # -S
      no-init = true;                   # -X
    };
  };
}
