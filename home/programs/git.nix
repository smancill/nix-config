{
  config,
  pkgs,
  ...
}:

let
  user = config.home.username;
  domain = "${user}.dev";
in
{
  programs.git = {
    enable = true;

    package = pkgs.gitFull;

    signing = {
      key = config.common.publicKey;
    };

    settings = {
      user = {
        name = "Sebastián Mancilla";
        email = "${user}@${domain}";
      };

      core = {
        autocrlf = false;
        editor = "vim";
        commitGraph = true;
        pager = "less -x1,9";
      };

      alias = {
        st = "status --short --branch";
        ap = "add --patch";
        au = "add --update";
        ci = "commit";
        ca = "commit --amend";
        cf = "commit --amend -C HEAD";
        cc = "commit --reset-author -c";
        rh = "reset --hard";
        br = "branch";
        co = "checkout";
        cm = "! git checkout $(git default)";
        di = "diff";
        ds = "diff --staged";
        dh = "diff HEAD";
        mm = "merge --verbose --no-ff --no-commit --log";
        pf = "push --force-with-lease";
        ra = "rebase --abort";
        ri = "rebase --interactive";
        rc = "rebase --continue";
        rg = "jump grep";

        default = "! git show-ref --verify --quiet refs/heads/main && echo main || echo master";
        root = "rev-parse --show-toplevel";
        hold = "! sh -c 'git update-ref refs/hold/$1 refs/heads/$1 && git branch -D $1' -";
        ls-held = "for-each-ref refs/hold/";
        hide = "update-index --assume-unchanged";
        unhide = "update-index --no-assume-unchanged";
        ls-hidden = "! git ls-files -v | grep '^[a-z]' | cut -c 3-";
        ls-ignored = "! git status --short --ignored | grep '^!!' | cut -c 4-";
        browse = "! git-browse";
        update = "! git-update";
      };

      checkout = {
        workers = 0;
      };

      color = {
        branch = "auto";
        diff = "auto";
        interactive = "auto";
        status = "auto";
        ui = "auto";
      };

      "color \"diff\"" = {
        meta = "magenta";
        oldMoved = 167;
        oldMovedAlternative = 168;
        newMoved = 72;
        newMovedAlternative = 77;
        oldMovedDimmed = 8;
        oldMovedAlternativeDimmed = 8;
        newMovedDimmed = 8;
        newMovedAlternativeDimmed = 8;
      };

      "color \"grep\"" = {
        filename = "green bold";
        lineNumber = "yellow bold";
        match = "yellow reverse";
      };

      "color \"status\"" = {
        changed = "red";
        untracked = "blue";
      };

      column = {
        tag = "auto";
      };

      commit = {
        verbose = true;
      };

      diff = {
        algorithm = "histogram";
        colorMoved = "plain";
        colorMovedWs = "allow-indentation-change";
        indentHeuristic = true;
        mnemonicprefix = true;
        tool = "vimdiff";
      };

      diff.gpg = {
        textconv = "gpg --no-tty --decrypt";
      };

      difftool = {
        prompt = false;
        trustExitCode = true;
      };

      fetch = {
        prune = true;
      };

      gc = {
        writeCommitGraph = true;
      };

      grep = {
        lineNumber = true;
        patternType = "perl";
      };

      init = {
        defaultBranch = "master";
      };

      interactive = {
        diffFilter = "diff-highlight";
        singleKey = true;
      };

      jump = {
        grepCmd = "rg --vimgrep --hidden --glob=!git --smart-case --sort=path";
      };

      log = {
        excludeDecoration = "refs/patches/*";
        follow = true;
        mailmap = true;
      };

      merge = {
        conflictstyle = "diff3";
        tool = "vimdiff1";
      };

      mergetool = {
        keepBackup = false;
      };

      mergetool.vimdiff1 = {
        hideResolved = true;
      };

      pager = {
        diff = "diff-highlight | less -F -X -x1,9";
        log = "diff-highlight | less -F -X";
        show = "diff-highlight | less -F -X -x1,9";
      };

      pull = {
        rebase = true;
      };

      push = {
        default = "simple";
      };

      rebase = {
        autosquash = true;
        autostash = true;
      };

      rerere = {
        enabled = true;
      };

      stash = {
        showPatch = true;
      };

      svn = {
        pushmergeinfo = true;
        rmdir = true;
      };

      tag = {
        sort = "version:refname";
      };

      versionsort = {
        suffix = [
          "a"
          "-a"
          "alpha"
          "-alpha"
          "ALPHA"
          "-ALPHA"
          "b"
          "-b"
          "betha"
          "-betha"
          "BETHA"
          "-BETHA"
          "rc"
          "-rc"
          "RC"
          "-RC"
        ];
      };
    };

    attributes = [
      "*.cpp diff=cpp"
      "*.cxx diff=cpp"
      "*.gif diff=image"
      "*.gpg diff=gpg filter=gpg"
      "*.java diff=java"
      "*.jpeg diff=image"
      "*.jpg diff=image"
      "*.png diff=image"
      "*.python diff=python"
      "*.rb diff=ruby"
      "*.svg diff=image"
      "*.tex diff=tex"
    ];

    ignores = [
      ".git_hooks/"
      "tags"
      ".tags"
      ".tags.*"
      ".notags"
      ".gutctags"
      ".vim/*.json"
      ".project.vim"
      ".vimrc"
      ".vim-spell.*"
      ".clang_complete"
      ".clangd"
      ".cache/"
      "compile_commands.json"
      "cscope.out"
      "*.swp"
      "*~"
      ".DS_Store"
      ".ignore"
      ".rgignore"
      ".fdignore"
      ".rsync-filter"
      ".stow-local-ignore"
      ".direnv"
      ".envrc"
    ];
  };

  home.packages = [
    pkgs.git-shift
    pkgs.git-when-merged
  ];

  home.file.".local/bin/diff-highlight" = {
    source = "${config.programs.git.package}/share/git/contrib/diff-highlight/diff-highlight";
  };

  home.file.".local/bin/git-browse" = {
    source = ../bin/git-browse;
  };

  home.file.".local/bin/git-jump" = {
    source = "${config.programs.git.package}/share/git/contrib/git-jump/git-jump";
  };

  home.file.".local/bin/git-update" = {
    source = ../bin/git-update;
  };

  programs.zsh = {
    siteFunctions = {
      gitk = ''
        if [ $# -eq 0 ]; then
          command gitk --exclude=refs/stacks/* --exclude=refs/patches/* --all 1>/dev/null &
        else
          command gitk "$@" 1>/dev/null &
        fi
      '';
    };
  };
}
