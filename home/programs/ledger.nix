{
  config,
  pkgs,
  ...
}:

{
  programs.ledger = {
    enable = true;

    settings = {
      sort = "date";
      date-format = "%Y-%m-%d";
      check-payees = true;
      strict = true;
      decimal-comma = true;
      start-of-week = "monday";
    };
  };

  programs.zsh = {
    shellAliases = {
      vl = "vim --cmd \"lcd ${config.common.dropboxDirectory}/Documents/finance\" -c \"e main.ldg\"";
    };
  };
}
