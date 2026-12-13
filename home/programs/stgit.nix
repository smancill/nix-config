{
  lib,
  pkgs,
  ...
}:

let
  wrapper = ''
    if [[ $# -eq 0 ]]; then
        local branch count
        branch=$(git rev-parse --abbrev-ref @)
        if git rev-parse --verify --quiet "refs/stacks/$branch" > /dev/null; then
            count=$(stg series -c)
            if [[ $count -gt 0 ]]; then
                command stg series --description --offsets
            else
                echo "stg: empty series" >&2
            fi
        else
            echo "stg: branch not initialized" >&2
            return 1
        fi
    elif [[ $1 == -* && ($1 != -h && $1 != --help && $1 != --version)]]; then
        command stg series "$@"
    else
        command stg "$@"
    fi
  '';
in

{
  home.packages = [
    pkgs.stgit
  ];

  programs.git = {
    settings = {
      stgit = {
        autoimerge = true;
        autostash = true;
        pager = "less -x1,9";
      };
      stgit.alias = {
        br = "branch";
        ci = "new --refresh --index";
        cf = "refresh --index";
        ca = "refresh --index --edit";
        di = "diff";
        ds = "diff --diff-option --staged";
        ri = "rebase --interactive";
      };
      stgit.color = {
        current = "green_foreground";
        applied = "yellow_foreground";
        hidden = "magenta_foreground";
      };
      stgit.edit = {
        verbose = true;
      };
    };
  };

  programs.zsh = {
    siteFunctions = {
      sg = wrapper;
    };

    completionInit = lib.mkAfter ''
      compdef _stg sg
    '';
  };
}
