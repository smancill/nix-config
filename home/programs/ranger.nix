{
  config,
  lib,
  pkgs,
  ...
}:

let
  cd = ''
    local tmpfile
    tmpfile=$(mktemp -t tmp.XXXXXX)
    command ranger --choosedir="$tmpfile" "''${@:-$(pwd)}"
    if [[ -f $tmpfile ]]; then
        if [ "$(cat -- "$tmpfile")" != "$(echo -n "$(pwd)")" ]; then
            cd -- "$(cat "$tmpfile")"
        fi
    fi
    rm -f -- "$tmpfile"
  '';
in

{
  programs.ranger = {
    enable = true;

    settings = {
      autosave_bookmarks = false;
      cd_tab_case = "smart";
      dirname_in_tabs = true;
      display_free_space_in_status_bar = false;
      hidden_filter = ''^\.|\.(?:pyc|pyo|bak|swp)$|^lost\+found$|^__(py)?cache__$|~.*\.(?:doc|xls|ppt)x?$|^Icon.$'';
      preview_files = false;
      save_backtick_bookmark = false;
      save_console_history = false;
      sort_case_insensitive = false;
      update_tmux_title = false;
      vcs_backend_git = "disabled";
    };

    mappings =
      let
        media = if pkgs.stdenv.hostPlatform.isDarwin then "/Volumes" else "/run/media/${config.home.username}";
      in
      {
        "!" = "console shell -w%space";
        "@" = "console -p9 shell -w  %%s";
        "<C-D>" = "move down=0.5 pages=True";
        "<C-U>" = "move up=0.5 pages=True";
        e = "edit";
        gd = "cd ~/Downloads";
        gv = "cd ${media}";
        cw = ''eval fm.execute_console("bulkrename") if fm.thisdir.marked_items else fm.open_console("rename ")'';
      };

    extraConfig = ''
      setinregex re=~/Downloads$ sort mtime
    ''
    + lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
      setinregex re=~/Downloads/bills$ sort_reverse True
      setinregex re=${config.common.dropboxDirectory}/Linux show_hidden True
    ''
    + ''
      copymap gt J
      copymap gt K
    '';

    rifle =
      let
        editor = cond: {
          condition = "label editor, ${cond}";
          command = "\${VISUAL:-$EDITOR} -- \"$@\"";
        };
        pager = cond: {
          condition = "label pager, ${cond}";
          command = "$PAGER -- \"$@\"";
        };
        quicklook = cond: {
          condition = "label quicklook, ${cond}, X, flag f";
          command = "qlmanage -p \"$@\"";
        };
        generic = if pkgs.stdenv.hostPlatform.isDarwin then "open" else "xdg-open";
        open = cond: {
          condition = "label open, ${cond}";
          command = "${generic} \"$@\"";
        };
        run = cond: binary: {
          condition = "label ${binary}, ${cond}, has ${binary}, X, flag f";
          command = "${binary} -- \"$@\"";
        };
        list = cond: {
          condition = "${cond}, has atool";
          command = "atool --list --each -- \"$@\" | $PAGER";
        };
        extract = cond: {
          condition = "${cond}, has atool";
          command = "atool --extract --each -- \"$@\"";
        };
      in
      [
        (editor "mime ^text")
        (pager "mime ^text")
        (editor "!mime ^text, ext xml|json|ya?ml|toml|conf|cfg|ini|env|csv|tex|py|pl|rb|rs|js|sh|php|dart|nim|patch")
        (pager "!mime ^text, ext xml|json|ya?ml|toml|conf|cfg|ini|env|csv|tex|py|pl|rb|rs|js|sh|php|dart|nim|patch")
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
        (quicklook "ext pdf|ps|djvu")
        (quicklook "ext docx?|xlsx?|pptx?")
        (quicklook "ext odt|ods|odp")
        (quicklook "ext epub|azw3|mobi|cbr|cbz")
        (quicklook "ext jpg|jpeg|png|webp|gif|tiff")
      ]
      ++ [
        # documents
        (open "ext pdf")
        (run "ext pdf|ps|djvu" "zathura")
        (run "ext epub|azw3|mobi" "ebook-viewer")
        (run "ext epub|azw3|mobi" "calibre")
        (run "ext epub" "zathura")
        (run "ext epub" "sigil")
        (open "ext cb[rz]")
        # media
        (run "mime ^audio|ogg$" "mpv")
        (run "mime ^video" "mpv")
        # archives
        (list "ext ace|ar|arc|bz2?|cab|cpio|cpt|deb|dgc|dmg|gz")
        (list "ext iso|jar|msi|pkg|rar|shar|tar|tgz|xar|xpi|xz|zip")
        (extract "ext 7z|ace|ar|arc|bz2?|cab|cpio|cpt|deb|dgc|dmg|gz")
        (extract "ext iso|jar|msi|pkg|rar|shar|tar|tgz|xar|xpi|xz|zip")
        # generic
        {
          condition = "label open, !ext pdf|ps|djvu|cb[rz]";
          command = "${generic} \"$@\"";
        }
      ];
  };

  programs.zsh = {
    shellAliases = {
      rr = "ranger";
      ro = "ranger-cd";
    };

    siteFunctions = {
      ranger-cd = cd;
    };
  };

  programs.bash = {
    shellAliases = {
      rr = "ranger";
    };
  };

  xdg.dataFile."ranger/mime.types".text = ''
    video/x-matroska mkv
  '';
}
