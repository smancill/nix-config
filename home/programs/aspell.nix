{
  pkgs,
  lib,
  config,
  ...
}:

let
  aspellWithDicts = pkgs.symlinkJoin {
    name = "aspellWithDicts-${pkgs.aspell.version}";
    paths = [
      pkgs.aspell
      pkgs.aspellDicts.en
      pkgs.aspellDicts.es
    ];
  };
in
{
  home.packages = [
    aspellWithDicts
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
    data-dir ${aspellWithDicts}/lib/aspell
    personal ${config.xdg.dataHome}/aspell/<lang>.pws
    repl ${config.xdg.dataHome}/aspell/<lang>.prepl
  '';
}
