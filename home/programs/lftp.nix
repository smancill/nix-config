{
  pkgs,
  ...
}:

{
  home.packages = [
    pkgs.lftp
  ];

  xdg.configFile."lftp/rc".text = ''
    set bmk:save-passwords no
    set cmd:save-cwd-history false
    set cmd:save-rl-history false
    set ftp:anon-pass ""
    set ftp:anon-user "anonymous"
    set ftp:ssl-protect-data true
    set ftp:ssl-force true
    set ftp:use-allo false
    set ssl:verify-certificate off
  '';
}
