{
  config,
  pkgs,
  ...
}:

let
  inet = if pkgs.stdenv.hostPlatform.isDarwin then "en0" else "wl*";
in
{
  home.packages = [
    pkgs.bmon
  ];

  xdg.configFile."bmon/bmon.conf".text = ''
    policy = '${inet},lo*'
  '';

  programs.zsh = {
    shellAliases = {
      bmon = "bmon -f ${config.xdg.configHome}/bmon/bmon.conf";
    };
  };
}
