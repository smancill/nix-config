final: prev:

let
  vim-custom =
    (final.vim-full.override {
      config = {
        vim = {
          gui = "none";
          darwin = final.stdenv.hostPlatform.isDarwin;
          lua = true;
          perl = false;
          ruby = false;
        };
      };
    }).overrideAttrs
      {
        pname = "vim-custom";
      };

in
{
  neovim = final.wrapNeovim final.neovim-unwrapped {
    withPython3 = true;
    withRuby = false;
    withNodeJs = true;
  };

  vim = final.symlinkJoin {
    name = "vim-${vim-custom.version}";
    paths = [ vim-custom ];

    # CoC support
    buildInputs = [
      final.makeWrapper
      final.nodejs
    ];
    postBuild = ''
      wrapProgram "$out/bin/vim" --prefix PATH : "${final.nodejs}/bin"
    '';
  };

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
