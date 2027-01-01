<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Ultimate Custom Night</h1>

*Ultimate Custom Night* (2018) by Scott Cawthon puts more than fifty characters of the *Five Nights
at Freddy's* series into one office; you choose who comes and how hard they are. It contains
flashing lights, loud noises and many jump scares. This runs the Windows version on Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `Ultimate Custom Night.7z`. It is not in the git repository; the zip version of
this project has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `Ultimate Custom Night.exe` | `8227058fc8b3245efa283c2c849a1a20fa48ccc37d6d5af10de100a338201196` |

Also about 0.6 GB of disk space. The graphics card needs a driver with Vulkan 1.3; everything from
about the last ten years has one.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/ultimate-custom-night -- install ~/Downloads/"Ultimate Custom Night.7z"
nix run github:KaleniG/ultimate-custom-night
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.ultimate-custom-night = {
  url = "github:KaleniG/ultimate-custom-night";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.ultimate-custom-night.nixosModules.default ];
programs.ultimate-custom-night.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.ultimate-custom-night.homeManagerModules.default ];
programs.ultimate-custom-night.enable = true;
```

Rebuild, then install the game itself once:

```sh
ultimate-custom-night install ~/Downloads/"Ultimate Custom Night.7z"
```

After that, *Ultimate Custom Night* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.ultimate-custom-night = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/UltimateCustomNight"
                      # null: ~/.local/share/ultimate-custom-night
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.ultimate-custom-night`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 7zip xdotool gcc-mingw-w64-i686 mesa-vulkan-drivers:i386 curl
```

Then, in the folder with this README:

```sh
./ultimate-custom-night install    # with the file or a folder behind it, if it is somewhere else
./ultimate-custom-night menu       # adds it to your app menu
./ultimate-custom-night            # starts it
```

## Fedora

```sh
sudo dnf install wine 7zip xdotool mingw32-gcc mesa-vulkan-drivers.i686 curl
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine 7zip xdotool mingw-w64-gcc lib32-vulkan-icd-loader curl
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `7z` (or `bsdtar`) for the archive,
`xdotool`, `i686-w64-mingw32-gcc`, a 32-bit Vulkan driver. Then use the same three commands as for
[Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Unpack the file and start `Ultimate Custom Night.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

It is played with the mouse and the keys that are shown on the screen. Escape or Alt + F4 leaves the
game.

All commands:

```
ultimate-custom-night                  start the game
ultimate-custom-night install [FILE]   set everything up
ultimate-custom-night menu             add the game to the app menu (not needed on NixOS)
ultimate-custom-night status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/ultimate-custom-night`; to keep it somewhere
else, set `ULTIMATECUSTOMNIGHT_DIR` to that folder, or `gameFolder` on [NixOS](#nixos). To remove
everything, delete that folder and, if you used `menu`, also
`~/.local/share/applications/ultimate-custom-night.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/ultimate-custom-night.png`.

## How it works

The game gets a Wine folder of its own. Only one bit in the installed copy is changed, see the next
paragraph.

**Memory.** Windows gives old programs 2 GB of memory. With Wine, that isn't enough for all the
pictures and sounds of this game, and it would crash in the middle of playing. One bit at the start
of a program says that it can handle 4 GB. The script sets it before the game starts.

**DXVK.** With Wine's own Direct3D 9, the lower half of the picture stays black in games made with
this engine. [DXVK](https://github.com/doitsujin/dxvk) draws it right. The Nix package brings it;
elsewhere, `install` downloads it.

**The mouse.** The engine of this game can draw a mouse pointer of its own. Then it holds the real
mouse in the middle of the screen and moves the pointer by as much as the mouse moves away from
there. With a mouse that only knows places, as in a virtual machine, it doesn't move at all.
`mouse/start.c` starts the game with `mouse/mouse.c` loaded into it, which puts the pointer where
the mouse is. This only changes the game in memory.

**Full screen.** The game makes its window as large as the desktop, but GNOME's bar would stay above
it. The script tells the desktop that the window is meant to be full screen.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/ultimate-custom-night/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.
- DXVK: [zlib license](https://github.com/doitsujin/dxvk/blob/master/LICENSE), by its authors.

`./make-zip "Ultimate Custom Night.7z"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
