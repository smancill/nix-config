{
  pkgs,
  lib,
  config,
  ...
}:

{
  home.packages = [
    pkgs.aspellWithDicts
  ];

  home.activation = {
    create-aspell-data-dir = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run mkdir -p ${config.xdg.dataHome}/aspell
    '';
  };

  home.sessionVariables = {
    ASPELL_CONF = "per-conf ${config.xdg.configHome}/aspell/aspell.conf";
  };

  xdg.configFile."aspell/aspell.conf".text = ''
    data-dir ${pkgs.aspellWithDicts}/lib/aspell
    personal ${config.xdg.dataHome}/aspell/<lang>.pws
    repl ${config.xdg.dataHome}/aspell/<lang>.prepl
  '';
}
