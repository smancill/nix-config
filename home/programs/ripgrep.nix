{
  lib,
  pkgs,
  ...
}:

let
  wrapper = ''
    local args=(--hidden --glob-case-insensitive --glob '!.git' --smart-case)
    if [[ -t 1 ]]; then
        if [[ -t 0 ]]; then
            args+=(--pretty)
        else
            args+=(--color=auto)
        fi
        (set -eo pipefail && command rg "''${args[@]}" "$@" | less -RFX)
    else
        command rg "''${args[@]}" "$@"
    fi
  '';
in
{
  programs.ripgrep = {
    enable = true;
  };

  programs.zsh = {
    siteFunctions = {
      rg = wrapper;
    };
  };
}
