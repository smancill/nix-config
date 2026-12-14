{
  pkgs,
  ...
}:

{
  programs.texlive = {
    enable = true;

    packageSet = pkgs.texliveSmall;

    # https://github.com/NixOS/nixpkgs/blob/master/pkgs/tools/typesetting/tex/texlive/pkgs.nix
    # https://ctan.dcc.uchile.cl/systems/texlive/tlnet/tlpkg/texlive.tlpdb
    extraPackages = ps: {
      inherit (ps)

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
      ;
    };
  };
}
