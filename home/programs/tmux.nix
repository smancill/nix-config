{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.tmux
  ];

  xdg.configFile."tmux/tmux.conf".text = ''
    # Setting the prefix from C-b to C-a
    set -g prefix C-a
    unbind C-b

    # Ensure that we can send Ctrl+A to other applications
    bind C-a send-prefix

    # Setting the delay between prefix and command
    set -s escape-time 0

    # Start windows and panes at 1 instead of 0
    set -g base-index 1
    set -g pane-base-index 1

    # Use vi keys
    set-window-option -g mode-keys vi
    # But emacs keys are better for command prompt
    set-window-option -g status-keys emacs

    # Splitting panes
    unbind %
    unbind '"'
    bind - split-window -v -c '#{pane_current_path}'
    bind s split-window -v -c '#{pane_current_path}'
    bind | split-window -h -c '#{pane_current_path}'
    bind v split-window -h -c '#{pane_current_path}'

    # New windows
    bind c new-window -c '#{pane_current_path}'

    # Zoom pane
    bind + resize-pane -Z

    # Moving between panes
    bind h select-pane -L
    bind j select-pane -D
    bind k select-pane -U
    bind l select-pane -R

    # Jump to last window/panel
    bind . last-window
    bind , last-pane

    # Moving windows
    bind-key -r < swap-window -t -1
    bind-key -r > swap-window -t +1

    # Pane resizing
    bind -r H resize-pane -L 5
    bind -r J resize-pane -D 5
    bind -r K resize-pane -U 5
    bind -r L resize-pane -R 5

    # Rename windows
    bind T command-prompt -I "#W" "rename-window '%%'"

    # Quit session, killing all windows
    bind Q kill-session

    # Mouse support
    set -g mouse on
    bind -T root WheelUpPane   if-shell -F -t = "#{alternate_on}" "send-keys -M" "select-pane -t =; copy-mode -e; send-keys -M"
    bind -T root WheelDownPane if-shell -F -t = "#{alternate_on}" "send-keys -M" "select-pane -t =; send-keys -M"

    # Status
    set-option -g status-justify left
    set-option -g status-interval 2
    set-option -g status-style bg=white,fg=black
    set-option -g status-left ""
    set-option -g status-right "#[fg=blue][#S]"

    set-window-option -g window-status-current-style bg=blue,fg=white

    set-window-option -g window-status-activity-style bg=green
    set-window-option -g window-status-bell-style bg=red
    set-window-option -g pane-active-border-style fg=green
    set-window-option -g pane-border-indicators arrows
    set-window-option -g pane-border-status off

    # Visual alerts
    set-option -g visual-activity off
    set-option -g visual-bell off

    set -g display-time 2000
    set -g display-panes-time 2000
    set -g history-limit 50000

    # Terminal settings
    set -g set-titles on
    set -g set-titles-string "#T"
    set -g set-titles-string "tmux [#S.#I] #T"
    set -g default-terminal "tmux-256color"
    set -g allow-passthrough on
    set -gw xterm-keys on
    set -as terminal-overrides ",xterm*:Tc:sitm=\E[3m"

    setw -g automatic-rename on
    setw -g aggressive-resize on

    # Copy/paste
    bind -Tcopy-mode-vi v send -X begin-selection
    bind -Tcopy-mode-vi y send -X copy-selection-and-cancel

    bind -Tcopy-mode-vi Y \
        send -X begin-selection \; \
        send -X end-of-line \; \
        send -X cursor-left \; \
        send -X copy-selection-and-cancel

    # Navigate prompt
    bind -Tcopy-mode-vi C-k \
        send -X start-of-line \; \
        send -X search-backward "└────" \; \
        send -X clear-selection \; \
        send -X jump-forward "%" \; \
        send -X next-word

    bind -Tcopy-mode-vi C-j \
        send -X start-of-line \; \
        send -X search-forward "└────" \; \
        send -X clear-selection \; \
        send -X jump-forward "%" \; \
        send -X next-word
  '';

  programs.zsh = {
    shellAliases = {
      tmux = "tmux -2";
    };
  };

  programs.bash = {
    shellAliases = {
      tmux = "tmux -2";
    };
  };
}
