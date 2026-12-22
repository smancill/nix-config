{
  pkgs,
  ...
}:

let
  copy = if pkgs.stdenv.hostPlatform.isDarwin then "pbcopy" else "wl-copy";
  paste = if pkgs.stdenv.hostPlatform.isDarwin then "pbpaste" else "wl-paste";
in
{
  home.packages = [
    pkgs.nh
    pkgs.nix-tree
    pkgs.nix-update
    pkgs.nixfmt
    pkgs.nixpkgs-review
  ];

  programs.direnv = {
    nix-direnv = {
      enable = true;
      package = pkgs.nix-direnv;
    };
  };

  programs.zsh = {
    siteFunctions = {
      ndeps = ''
        local target=$1
        if [ ! -r "$target" ]; then
            target=$(unalias "$target" >/dev/null 2>&1; whence -p "$1")
        fi
        target=$(realpath "$target")
        nix-store --query --references "$target"
      '';

      nrdeps = ''
        local target=$1
        if [ ! -r "$target" ]; then
            target=$(unalias "$target" >/dev/null 2>&1; whence -p "$1")
        fi
        target=$(realpath "$target")
        nix-store --query --referrers "$target"
      '';

      nbuild = ''
        nix build --arg overlays [] --json --log-format bar-with-logs -f . "$@"
      '';

      nsri = ''
        local input=''${1:-$(${paste})}
        if [ -z "$input" ]; then
            echo "error: empty clipboard" >&2
            return 1;
        fi
        ( set -o pipefail; nix-flakes hash to-sri "$input" | tee >(tr -d '\n' | ${copy}))
      '';

      nixpkgs-review = ''
        local subcmd=$1
        shift
        command nixpkgs-review "$subcmd" --build-args="--log-format bar-with-logs --max-jobs 1" "$@"
      '';
    };
  };
}
