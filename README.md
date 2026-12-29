<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">American McGee's Alice</h1>

*American McGee's Alice* is a game from 2000 by Rogue Entertainment and Electronic Arts, built on
the engine of Quake III: Alice returns to a Wonderland that has gone mad. This is about the
version of 2011, with better textures, which came with *Alice: Madness Returns*. It runs it on
Linux with Wine: in full screen or in a small window, in widescreen, and with a gamepad.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself. It is not in the git repository; the zip version of this folder has it next to
this README. Either of these works:

- `American McGee's Alice.7z`, SHA-256
  `b253bb2c9c875f1838a711d0fe4f12f4bc2c6207db3baae6431af962eca8705d`
- The folder `Alice1` of an *Alice: Madness Returns* that includes the first game. Not tested here.

`alice.exe` in there should have the SHA-256
`08bcbe4b549633b24c90a1ab36bf516bd8873432c68b37248c98ee4225506e50`.

Also 1.5 GB of disk space, and any graphics card with OpenGL.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/american-mcgees-alice -- install ~/Downloads/"American McGee's Alice.7z"
nix run github:KaleniG/american-mcgees-alice
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.american-mcgees-alice = {
  url = "github:KaleniG/american-mcgees-alice";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.american-mcgees-alice.nixosModules.default ];
programs.american-mcgees-alice.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.american-mcgees-alice.homeManagerModules.default ];
programs.american-mcgees-alice.enable = true;
```

Rebuild, then install the game itself once:

```sh
american-mcgees-alice install ~/Downloads/"American McGee's Alice.7z"
```

After that, *American McGee's Alice* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/american-mcgees-alice";`, or
`nix run path:. -- install` and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.american-mcgees-alice = {
  gameFolder = null;  # where the game and your saved games go; e.g. "$HOME/Games/Alice"
                      # null: ~/.local/share/american-mcgees-alice
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.american-mcgees-alice`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 7zip x11-xserver-utils zenity
```

Then, in the folder with this README:

```sh
./american-mcgees-alice install    # with the game's file behind it, if it is somewhere else
./american-mcgees-alice menu       # adds it to your app menu
./american-mcgees-alice            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xrandr zenity
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xorg-xrandr zenity
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine with support for 32-bit programs, `7z` (or `bsdtar`) and `xrandr`. With `zenity`, the
game can ask how to start. Then use the same three commands as for
[Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it, and you don't need it: unpack the `.7z` file and start `alice.bat` in
`Alice1\bin`. Choose the resolution in the game's settings, under *Video*. For the wide view,
see [How it works](#how-it-works). Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the command
`alice.exe -RunningFromAlice2`. Not tested here.

## Playing

| | Keyboard and mouse | Gamepad |
| --- | --- | --- |
| Walk | W, A, S, D | Left stick |
| Look around | Mouse | Right stick |
| Attack, second attack | Left and right click | RB and LB |
| Jump, swim up | Space | A |
| Use, crouch | Enter, F | B |
| Choose a weapon | Mouse wheel, 1 to 9 and 0 | X and Y |
| Ask the Cheshire Cat | C | Back |
| Wide view, if it is lost | F10 | |
| Save and load quickly | F4 and F1 | |
| Menu, skip a scene | Escape | Start opens the menu |

Connect the gamepad before you start the game. In the menus, use the mouse or the arrow keys and
Enter. All keys can be changed in the game's settings.

**Full screen or a small window:** the game asks when it starts. To skip the question, right-click
the game in the app menu, or use one of these commands:

```
american-mcgees-alice                  start the game; asks whether to use full screen or a window
american-mcgees-alice play             start it in full screen
american-mcgees-alice window [SIZE]    start it in a window, 1280x720 if you don't say how large
american-mcgees-alice install [FILE]   set everything up from the game's file
american-mcgees-alice menu             add the game to the app menu (not needed on NixOS)
american-mcgees-alice status           show what is installed where
```

Leave the resolution in the game's own settings alone: it is set at each start.

`status` also shows the folder with your saved games. To move them to another PC, copy that folder.
Everything is in `~/.local/share/american-mcgees-alice`; to keep it somewhere else, set `ALICE_DIR`
to that folder, or `gameFolder` on [NixOS](#nixos). To remove everything, delete that folder and,
if you used `menu`, also `~/.local/share/applications/american-mcgees-alice.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/american-mcgees-alice.png`.

## How it works

No file of the game is changed. The script starts it with Wine, in a Wine folder of its own.

**`-RunningFromAlice2`** is how *Madness Returns* starts it. Without that, this version ends
at once.

**The window** is a small Windows desktop that Wine draws, of exactly the size the picture should
have. The game can't change the resolution of your real screen there.

**The resolution.** This version only knows a resolution by its number in Windows' list of them,
and that list is different for each screen. The game writes the size it got to its log; the script
reads that, tries the next number if it was the wrong one, and remembers the right one. So the
first start in a new size can take some seconds longer.

**The wide view.** On a wide screen, the game cuts off the top and bottom of the 4:3 picture
instead of showing more at the sides. The console command `fov` changes that, but the game forgets
it in each new level. The script therefore ties it to walking forward: the W key runs
`+forward; fov 106.3` (for 16:9; 100.4 for 16:10). If you give *forward* another key in the settings,
press F10 in each level instead.

**The gamepad.** The game has support for joysticks, but it is turned off, and its buttons are
numbered for another driver. The script turns it on and sets the buttons once, at the first start.

Tested in December 2026 with Wine 11 on NixOS, and on Debian 13, Fedora 43 and Arch. The gamepad was
a simulated one, on NixOS.

## If something doesn't work

- **It is in the wrong size:** delete the file `sizes` in the game's folder.
- **The mouse does nothing, in a virtual machine:** the virtual mouse sends positions, but the game
  needs movements. The keyboard and a gamepad work.
- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/american-mcgees-alice/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front. What the game says
  is in `Alice1/bin/base/qconsole.log`.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- *American McGee's Alice* and its pictures, including the one in `icon.png`: © Electronic Arts Inc.
  This project has nothing to do with them. Please don't upload the game here or ask for it in the
  issues.

`./make-zip "American McGee's Alice.7z"` packs this folder together with the game into a zip in
`dist/`, or in the folder you name behind it, for your own computers (needs `zip`).
