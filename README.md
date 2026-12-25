# Last Bar

![Four mazes in a row, shaped like a battery, with only one lit](art/cover.png)

A small maze game for the R36S and other Linux handhelds. The battery is your only light.

Hold the light and you can see the maze, but it drains the battery and lets the thing in there move. Let go and you walk from memory. Hit a wall in the dark and it hears you. Get to the charger before the last bar runs out. Your score is whatever battery is left. Every maze is new, and there are ten levels.

**[Play it in your browser](https://shahal806.github.io/last-bar/)** or [watch all ten levels being finished](https://shahal806.github.io/workshop/projects/last-bar/#watch) (3:41, with sound).

[![Level 1: short flashes of light, then the whole maze once the charger is reached](media/gameplay.gif)](https://shahal806.github.io/workshop/projects/last-bar/#watch)

## Get the game

| For | Download | How to start it |
|--|--|--|
| Windows, 64-bit | [last-bar-windows.zip](https://github.com/Shahal806/lastbar/raw/main/dist/last-bar-windows.zip) | Extract the folder and open `Last Bar.exe` |
| R36S and other handhelds with PortMaster | [lastbar.zip](https://github.com/Shahal806/lastbar/raw/main/dist/lastbar.zip) | Extract into the `ports` folder, so `Last Bar.sh` sits next to the other ports, then restart the menu |
| Chrome, Edge, Brave and other Chromium browsers | [last-bar-extension.zip](https://github.com/Shahal806/lastbar/raw/main/dist/last-bar-extension.zip) | Extract it, open `chrome://extensions`, turn on Developer mode, choose **Load unpacked** and pick the folder. Then click the battery icon |
| Linux and macOS | [last-bar.love](https://github.com/Shahal806/lastbar/raw/main/dist/last-bar.love) | Install [LÖVE 11.5](https://love2d.org/) and open the file |
| Any browser, phones too | [Nothing to download](https://shahal806.github.io/last-bar/) | Open the link |

The Windows program isn't signed, so Windows may ask before opening it the first time: **More info**, then **Run anyway**. [SHA256SUMS.txt](dist/SHA256SUMS.txt) lists the fingerprint of every download.

The extension asks for no permissions and works offline. It isn't in the Chrome Web Store, and the port isn't in the PortMaster catalogue yet.

### What has been tested

| Edition | Tried on |
|--|--|
| PortMaster | An R36S with dArkOSen. Other firmwares haven't been tried yet, so reports are welcome |
| Windows | Wine on Linux |
| Extension | Chromium |
| Browser | Chrome |
| `.love` | Linux. Not tried on a Mac |

## Controls

| Button | Keyboard | Action |
|--|--|--|
| D-pad or either stick | Arrows or WASD | Walk |
| Hold A, B, L1 or R1 | Hold Space | Light |
| X or Y on the title or pause screen | H | How to play |
| Start | Enter or Esc | Pause, skip a lesson |
| Left and right on the title or result screen | Left and right | Choose a level you have reached |
| Select + Start | F11 | Quit on a handheld, full screen on a computer |

## Building it

    love game                                       # run from source
    ./build.sh                                      # PortMaster zip, .love and extension
    windows/build.sh path/to/love-11.5-win64.zip    # Windows zip

The game itself is in `game`. The browser version and the extension share the files in `web`.

## Tests

    tests/run.sh /path/to/love
    tests/play.sh /path/to/love pictures

The first replays recorded games and checks the rules. The second plays the whole game by itself and saves pictures. It needs a screen, or `xvfb-run`.

## Licence

MIT, see [LICENSE](LICENSE). Other people's work is listed in [THIRD-PARTY.md](THIRD-PARTY.md).
