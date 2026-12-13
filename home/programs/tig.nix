{
  pkgs,
  ...
}:

let
  dispatcher = pkgs.writeShellScript "git-wrapper" ''
    branch=$(git rev-parse --abbrev-ref @)

    if git rev-parse --verify --quiet "refs/stacks/$branch" > /dev/null; then
        case "$1" in
            commit)
                shift
                stg new --refresh --index "$@"
                ;;
            amend)
                shift
                stg refresh --index "$@"
                ;;
            *)
                echo unsupported command: $1 >&2
                exit 1
                ;;
        esac
    else
        case "$1" in
            commit)
                shift
                git commit "$@"
                ;;
            amend)
                shift
                git commit --amend "$@"
                ;;
            fixup)
                shift
                git commit --fixup "$@"
                ;;
            *)
                echo unsupported command: $1 >&2
                exit 1
                ;;
        esac
    fi
  '';
in
{
  home.packages = [
    pkgs.tig
  ];

  programs.zsh = {
    shellAliases = {
      s = "tig status";
      a = "tig --exclude=refs/stash --exclude=refs/patches/* --exclude=refs/stacks/* --decorate-refs-exclude=refs/patches/* --all";
    };
  };

  xdg.configFile."tig/config".text =
    let
      clip = if pkgs.stdenv.hostPlatform.isDarwin then "pbcopy" else "wl-copy";
      cref = "git show --format='%h (%s, %ad)' --date=short --no-patch";
    in
    ''
      # Options

      set blame-view = id:yes,color file-name:auto author date:relative line-number:yes,interval=1 text
      set diff-options = --indent-heuristic --histogram
      set diff-highlight = yes
      set history-size = 0
      set mailmap = yes
      set main-view-date-local = yes
      # set main-view-date-format = "%Y-%m-%d %H:%M"
      set main-view-id = yes
      set mouse = yes
      set mouse-scroll = 1
      set refresh-mode = auto
      set show-changes = no
      set wrap-search = no

      color cursor-blur white green bold

      # Bindings

      bind generic g  none
      bind generic gg move-first-line
      bind generic gj next
      bind generic gk previous
      bind generic gp parent
      bind generic gP back
      bind generic gn view-next

      bind main    G  move-last-line
      bind generic G  move-last-line

      bind generic f  none
      bind generic b  none
      bind generic f  scroll-page-down
      bind generic b  scroll-page-up
      bind generic <Ctrl-f> scroll-page-down
      bind generic <Ctrl-b> scroll-page-up

      bind main B @git branch "%(prompt Branch name: )" %(commit)
      bind main C !git checkout %(commit)
      bind main M !git merge --ff-only %(commit)
      bind main R <git rebase --interactive --rebase-merges %(commit)
      bind main P ?git cherry-pick %(commit)

      bind main Y @sh -c "printf '%s' %(commit) | ${clip}"
      bind diff Y @sh -c "printf '%s' %(commit) | ${clip}"

      bind main gR @sh -c "${cref} %(commit) | tr -d '\\\n' | ${clip}"
      bind diff gR @sh -c "${cref} %(commit) | tr -d '\\\n' | ${clip}"

      bind status C !${dispatcher} commit
      bind status A !${dispatcher} amend
      bind status F !${dispatcher} fixup %(prompt)
      bind status P !git add --patch -- %(file)
      bind status Z !git add -N -- %(file)
      bind status U !git checkout --patch -- %(file)

      bind status S !git stash push --patch --message %(prompt)
      bind status Y @sh -c "printf '%s' %(file) | ${clip}"

      bind status D !>vim +Gdiffsplit! -- %(file)
      bind status T ?rm -f -- %(file)

      bind diff  } :/^@@
      bind diff  { :?^@@
      bind stage } :/^@@
      bind stage { :?^@@

      bind stage D !>vim +Gdiffsplit! -- %(file)
      bind stage E !>vim +Gedit -- %(file)

      bind stash D ?git stash drop %(stash)
      bind stash A ?git stash apply %(stash)
      bind stash B ?git stash branch %(prompt) %(stash)
    '';
}
