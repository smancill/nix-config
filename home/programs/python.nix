{
  config,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.python3
  ];

  home.sessionVariables = {
    MPLCONFIGDIR = "${config.xdg.configHome}/matplotlib";
    PIP_CONFIG_FILE = "${config.xdg.configHome}/pip/pip.conf";
    PYTHONPYCACHEPREFIX = "${config.xdg.cacheHome}/python";
    PYTHONSTARTUP = "${config.xdg.configHome}/python/pythonrc";
    PYTHON_HISTORY = "${config.xdg.stateHome}/python/history";
  };

  programs.zsh = {
    sessionVariables = {
      VIRTUAL_ENV_DISABLE_PROMPT = 1;
    };
  };

  xdg.configFile."pip/pip.conf".text = ''
    # pip config

    [install]
    user = false
    verbose = true
    require-virtualenv = true

    [uninstall]
    require-virtualenv = true

    [list]
    format = columns
  '';

  xdg.configFile."python/pythonrc".text = ''
    #/usr/bin/env python3
    import readline

    # Disable Python history file (https://unix.stackexchange.com/a/368513)
    # Doesn't work with Python13 new REPL
    readline.write_history_file = lambda *args: None
  '';
}
