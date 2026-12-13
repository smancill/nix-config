{
  pkgs,
  ...
}:

let
  wrapper =
    (
      if pkgs.stdenv.hostPlatform.isDarwin then
        ''
          export DYLD_FORCE_FLAT_NAMESPACE=1
          export DYLD_INSERT_LIBRARIES=${pkgs.libfaketime}/lib/faketime/libfaketime.1.dylib
        ''
      else
        ''
          export LD_PRELOAD=${pkgs.libfaketime}/lib/libfaketime.so.1
        ''
    )
    + ''
      if [[ $# -eq 1 ]]; then
          export FAKETIME=$1
          RPROMPT='%F{magenta}FAKETIME[$FAKETIME]%f'
      else
          RPROMPT='%F{magenta}FAKETIME%f'
      fi
      date
    '';
in
{
  home.packages = [
    pkgs.libfaketime
  ];

  programs.zsh = {
    siteFunctions = {
      with-fake-time = wrapper;
    };
  };
}
