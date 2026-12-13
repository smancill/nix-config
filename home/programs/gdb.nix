
{
  config,
  lib,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.gdb
    pkgs.gdb-dashboard
  ];

  xdg.configFile."gdb/gdbinit".text = ''
    set breakpoint pending on
    set debuginfod enabled off
    set history filename ${config.xdg.stateHome}/gdb/history
    set history save
  '';

  xdg.configFile."gdb-dashboard/init".text = ''
    dashboard -layout expression source stack breakpoints !variables
    dashboard -enabled off
    dashboard source -style height 16
  '';

  programs.zsh = {
    siteFunctions = {
      gdb-tmux = lib.mkIf config.programs.fzf.enable ''
        local id tty
        id=$(tmux split-window -hPF "#D" "tail -f /dev/null")
        tty=$(tmux display-message -p -t "$id" '#{pane_tty}')
        tmux last-pane
        gdb -ex "dashboard -enabled on" -ex "dashboard -output $tty" "$@"
        tmux kill-pane -t "$id"
      '';
    };
  };
}
