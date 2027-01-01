{ lib
, stdenv
, fetchurl
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libnotify
, p7zip
, util-linux
, xdotool
, pkgsCross
  # Where the game is kept, e.g. "$HOME/Games/UltimateCustomNight".
  # null: ~/.local/share/ultimate-custom-night
, gameFolder ? null
}:

let
  # Only its d3d9.dll, for 32-bit programs
  dxvk = fetchurl {
    url = "https://github.com/doitsujin/dxvk/releases/download/v2.7.1/dxvk-2.7.1.tar.gz";
    hash = "sha256-2Fznx59X7NdlqqG55wB8uHXm/en20zHfeZvOc9UTzoc=";
  };

  # Two small Windows programs that are loaded with the game, see the folder mouse
  helper = (pkgsCross.mingw-msvcrt-i686 or pkgsCross.mingw32).stdenv.mkDerivation {
    name = "ultimate-custom-night-helper";
    src = ./mouse;
    buildPhase = ''
      $CC -O2 -Wall -Wextra -static -o start.exe start.c
      $CC -O2 -Wall -Wextra -static -shared -o mouse.dll mouse.c
    '';
    installPhase = "install -Dm644 -t $out start.exe mouse.dll";
  };

  wrapperArgs = [
    "--set" "ULTIMATECUSTOMNIGHT_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export ULTIMATECUSTOMNIGHT_DIR="''${ULTIMATECUSTOMNIGHT_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "ultimate-custom-night";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./ultimate-custom-night ./icon.png ./mouse ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  dontConfigure = true;
  dontBuild = true;

  desktopItems = [
    (makeDesktopItem {
      name = "ultimate-custom-night";
      desktopName = "Ultimate Custom Night";
      comment = "Fifty mascots, one night, your choice";
      exec = "ultimate-custom-night";
      icon = "ultimate-custom-night";
      categories = [ "Game" ];
      startupWMClass = "ultimate custom night.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 ultimate-custom-night $out/bin/ultimate-custom-night
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/ultimate-custom-night.png
    mkdir -p $out/share/ultimate-custom-night
    tar -xzf ${dxvk} -C $out/share/ultimate-custom-night --strip-components=2 dxvk-2.7.1/x32/d3d9.dll
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/ultimate-custom-night ${lib.escapeShellArgs wrapperArgs} --set ULTIMATECUSTOMNIGHT_DXVK $out/share/ultimate-custom-night/d3d9.dll --set ULTIMATECUSTOMNIGHT_HELPER ${helper}
  '';

  meta = {
    description = "Setup and launcher for Ultimate Custom Night (2018) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/ultimate-custom-night";
    license = lib.licenses.mit;
    mainProgram = "ultimate-custom-night";
    platforms = [ "x86_64-linux" ];
  };
}
