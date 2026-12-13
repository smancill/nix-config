
{
  config,
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.gopass
  ];

  xdg.configFile."gopass/config".text = ''
    [mounts]
        path = ${config.common.dropboxDirectory}/Documents/pass
  '';
}
