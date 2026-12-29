{ lib
, stdenvNoCC
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
, coreutils
, gawk
, gnugrep
, gnused
, libnotify
, p7zip
, util-linux
, xrandr
, zenity
  # Where the game and its saved games are kept, e.g. "$HOME/Games/Alice".
  # null: ~/.local/share/american-mcgees-alice
, gameFolder ? null
}:

let
  wrapperArgs = [
    "--set" "ALICE_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackages.stable coreutils gawk gnugrep gnused libnotify p7zip util-linux xrandr zenity
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export ALICE_DIR="''${ALICE_DIR:-${gameFolder}}"''
  ];
in
stdenvNoCC.mkDerivation {
  pname = "american-mcgees-alice";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./american-mcgees-alice ./icon.png ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  dontConfigure = true;
  dontBuild = true;

  desktopItems = [
    (makeDesktopItem {
      name = "american-mcgees-alice";
      desktopName = "American McGee's Alice";
      comment = "A dark journey through Wonderland";
      exec = "american-mcgees-alice choose";
      icon = "american-mcgees-alice";
      categories = [ "Game" ];
      startupWMClass = "explorer.exe"; # Wine's desktop window, which the game runs in
      actions.full = { name = "Play in Full Screen"; exec = "american-mcgees-alice play"; };
      actions.window = { name = "Play in a Small Window"; exec = "american-mcgees-alice window"; };
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 american-mcgees-alice $out/bin/american-mcgees-alice
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/american-mcgees-alice.png
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/american-mcgees-alice ${lib.escapeShellArgs wrapperArgs}
  '';

  meta = {
    description = "Setup and launcher for American McGee's Alice with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/american-mcgees-alice";
    license = lib.licenses.mit;
    mainProgram = "american-mcgees-alice";
    platforms = [ "x86_64-linux" ];
  };
}
