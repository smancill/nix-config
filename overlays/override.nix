final: prev:

let
  overridePriority =
    pkg: priority:
    pkg.overrideAttrs (oldAttrs: {
      meta = oldAttrs.meta // {
        priority = priority;
      };
    });

  overrideOutputs =
    pkg: outputs:
    pkg.overrideAttrs (oldAttrs: {
      meta = oldAttrs.meta // {
        outputsToInstall = outputs;
      };
    });

  gnu =
    let
      gnuWrapper =
        orig: binaries:
        final.runCommand "${orig.pname}-wrapped-${orig.version}" { } ''
          mkdir -p $out/bin
          man=${if orig ? man then orig.man else orig}
          for i in ${binaries}; do
              ln -s ${orig}/bin/$i $out/bin/g$i
              if [ -f $man/share/man/man1/$i.1.gz ]; then
                  mkdir -p $out/share/man/man1
                  ln -s $man/share/man/man1/$i.1.gz $out/share/man/man1/g$i.1.gz
              elif [ -f $man/share/man/man5/$i.5.gz ]; then
                  mkdir -p $out/share/man/man5
                  ln -s $man/share/man/man5/$i.5.gz $out/share/man/man5/g$i.5.gz
              fi
          done
        '';
    in
    {
      # TODO: fix
      awk = final.gawkInteractive;

      coreutils =
        let
          full = final.coreutils-full;
          pref = final.coreutils-prefixed;
        in
        final.runCommand "coreutils-wrapped-${pref.version}" { } ''
          mkdir -p $out/bin $out/share/man/man1
          for i in ${pref}/bin/*; do
              ln -s $i $out/bin/$(basename $i)
          done
          for i in ${full}/share/man/man1/*; do
              ln -s $i $out/share/man/man1/g$(basename $i)
          done
          rm $out/share/man/man1/gcoreutils.1.gz
        '';

      diffutils = gnuWrapper final.diffutils "cmp diff diff3 sdiff";

      findutils = gnuWrapper final.findutils "find xargs";

      grep = gnuWrapper final.gnugrep "grep egrep fgrep";

      make = gnuWrapper final.gnumake "make";

      man-db = gnuWrapper final.man-db "apropos man manpath whatis";

      sed = gnuWrapper final.gnused "sed";

      tar = gnuWrapper final.gnutar "tar";

      # gnu-indent
      # gnu-time
      # gnu-units
      # gnu-which
      # libtool
    };

  latexPackages = {
    # https://github.com/NixOS/nixpkgs/blob/master/pkgs/tools/typesetting/tex/texlive/pkgs.nix
    # https://ctan.dcc.uchile.cl/systems/texlive/tlnet/tlpkg/texlive.tlpdb
    texlive = final.texliveSmall.withPackages(ps: with ps; [
      ## scheme-basic
      collection-basic
      collection-latex

      ## other collections
      collection-latexrecommended
      collection-metapost
      collection-luatex

      ## collection-binextra
      chktex
      latexmk
      pdfjam
      pdfcrop

      ## collection-fontsrecommended
      courier
      eurosym
      helvetic
      lm
      lm-math
      times
      tipa

      ## collection-langspanish
      babel-spanish
      hyphen-english
      hyphen-spanish

      ## collection-latexextra
      upquote

      ## org-mode
      capt-of
      dvipng
      dvisvgm
      # framed
      # fvextra
      # minted
      ulem
      wrapfig

      ## pandoc
      # biblatex
      physics
      siunitx
      framed
      tabularray
      # logreq
      # titlesec
      # preprint
    ]);
  };
in
{
  aspellWithDicts = final.symlinkJoin {
    name = "aspellWithDicts-${final.aspell.version}";
    paths = [
      final.aspell
      final.aspellDicts.en
      final.aspellDicts.es
    ];
  };

  atool = prev.atool.overrideAttrs (oldAttrs: {
    patches = [
      (final.fetchpatch {
        url = "https://github.com/solsticedhiver/atool2/commit/d33619f67ea02b6121db443177542e3c3f431d5e.patch";
        hash = "sha256-BKWII2JDMaCV55CY4qknRbWN1PnrYh8cncZ5YFjZVek=";
      })
      (final.fetchpatch {
        url = "https://github.com/solsticedhiver/atool2/commit/6ab3ff5088590a7b22e0f57c3c651c3227c6425d.patch";
        hash = "sha256-s9KNvZCbDMURPf63++xuH+Mt5ILRpJHO48KfpG7elhw=";
      })
    ];
    postPatch = ''
      substituteInPlace atool \
          --replace-fail "'.'.''$::PROGRAM.'rc';" "'.config/'.''$::PROGRAM.'/'.''$::PROGRAM.'rc';"
    '';
    postInstall = ''
      mkdir -p $out/etc
      cat << EOF > $out/etc/atool.conf
      path_cat ${final.coreutils}/bin/cat
      path_diff ${final.diffutils}/bin/diff
      path_find ${final.findutils}/bin/find
      path_tar ${final.gnutar}/bin/tar
      path_xargs ${final.findutils}/bin/xargs
      EOF
    '';
    desktopItems = [ ];
  });

  fzf =
    let
      orig = prev.fzf;
    in
    final.runCommand "${orig.pname}-wrapped-${orig.version}" { version = orig.version; } ''
      # Link binaries
      mkdir -p $out/bin $out/share/man/man1
      for i in fzf fzf-tmux; do
          ln -s ${orig}/bin/$i $out/bin
          ln -s ${orig.man}/share/man/man1/$i.1.gz $out/share/man/man1
      done

      # Link Vim plugin
      mkdir -p $out/share/vim-plugins
      ln -s ${orig}/share/vim-plugins/fzf $out/share/vim-plugins

      # Install shell scripts (patch missed binaries)
      mkdir -p $out/share/fzf
      cp ${orig}/share/fzf/*.{zsh,bash} $out/share/fzf
      sed -i -E \
          -e "s@command find @${final.findutils}/bin/find @" \
          -e "s@(command grep|grep( -[[:alpha:]]))@${final.gnugrep}/bin/grep\2@g" \
          -e "s@sed ([[:digit:]'-])@${final.gnused}/bin/sed \1@g" \
          -e "s@__fzf_awk=awk@__fzf_awk=${final.gawk}/bin/awk@" \
          $out/share/fzf/*

      # Install shell integration
      # Taken from the install script
      for shell in bash zsh; do
          cat <<SCRIPT > $out/share/fzf/fzf.$shell
      # Auto-completion
      # ---------------
      [[ \$- == *i* ]] && source "$out/share/fzf/completion.$shell"

      # Key bindings
      # ------------
      source "$out/share/fzf/key-bindings.$shell"
      SCRIPT
      done
    '';

  gnu-wrapped = gnu;

  gradle-completion = prev.gradle-completion.overrideAttrs (oldAttrs: {
    postPatch = ''
      substituteInPlace _gradle \
          --replace 'cache_dir="$HOME/.gradle/completion"' 'cache_dir="''${GRADLE_USER_HOME:-HOME/.gradle}/completion"'
    '';
  });

  texlive-minimal = overridePriority latexPackages.texlive 4;

  mr = prev.mr.overrideAttrs (oldAttrs: {
    patches = [
      ./patches/mr/use-xdg.patch
    ];
  });

  ranger = prev.ranger.overrideAttrs (oldAttrs: {
    patches = [
      ./patches/ranger/fix-mimetypes.patch
    ];
  });

  zathura =
    let
      icons = final.fetchurl {
        url = "https://raw.githubusercontent.com/homebrew-zathura/homebrew-zathura/refs/heads/master/zathura-brosasaki.icns";
        hash = "sha256-gKXv8yRVISdh0OYXt1bo/MsQ/8B/4R6dFo0dU06wkFo=";
      };
    in
    prev.zathuraPkgs.zathuraWrapper.overrideAttrs (oldAttrs: {
      nativeBuildInputs = [
        final.makeBinaryWrapper
      ];
      buildCommand = oldAttrs.buildCommand + ''
        app=$out/Applications/zathura.app

        mkdir -p $app/Contents/MacOS
        mkdir -p $app/Contents/Resources

        makeBinaryWrapper ${final.zathuraPkgs.zathura_core.bin}/bin/zathura $app/Contents/MacOS/zathura \
            --prefix PATH ":" "${final.lib.makeBinPath [ final.file ]}" \
            --prefix ZATHURA_PLUGINS_PATH : "$out/lib/zathura"

        mkdir -p $out/bin
        rm -f $out/bin/zathura
        ln -s $app/Contents/MacOS/zathura $out/bin/zathura

        cat << EOF > $app/Contents/Info.plist
        <?xml version="1.0" encoding="UTF-8"?>
        <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
        <plist version="1.0">
            <dict>
                <key>CFBundleName</key>
                <string>zathura</string>
                <key>CFBundleDisplayName</key>
                <string>zathura</string>
                <key>CFBundleIdentifier</key>
                <string>com.pwmt.zathura</string>
                <key>CFBundleVersion</key>
                <string>${final.zathuraPkgs.zathura_core.version}</string>
                <key>CFBundleDocumentTypes</key>
                <array>
                    <dict>
                      <key>CFBundleTypeExtensions</key>
                      <array>
                          <string>pdf</string>
                          <string>ps</string>
                          <string>djvu</string>
                          <string>cbr</string>
                          <string>cbz</string>
                      </array>
                      <key>CFBundleTypeIconFile</key>
                      <string>AppIcon</string>
                      <key>CFBundleTypeName</key>
                      <string>Documents</string>
                      <key>CFBundleTypeRole</key>
                      <string>Viewer</string>
                    </dict>
                </array>
                <key>CFBundleExecutable</key>
                <string>zathura</string>
                <key>CFBundlePackageType</key>
                <string>APPL</string>
                <key>CFBundleIconFile</key>
                <string>AppIcon</string>
            </dict>
        </plist>
        EOF

        cp ${icons} $app/Contents/Resources/AppIcon.icns
      '';
    });
}
