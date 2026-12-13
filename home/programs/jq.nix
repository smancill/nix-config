{
  lib,
  pkgs,
  ...
}:

let
  wrapper = ''
    if [[ -t 1 ]]; then
        (set -eo pipefail && command jq -C "$@" | less -RFX)
    else
        command jq "$@"
    fi
  '';
in
{
  programs.jq = {
    enable = true;
  };

  programs.zsh = {
    siteFunctions = {
      jq = wrapper;
    };
  };
}
