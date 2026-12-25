# Last Bar

![Four mazes in a row, shaped like a battery, with only one lit](art/cover.png)

A small maze game for the R36S and other Linux handhelds. The battery is your only light.

Hold the light and you can see the maze, but it drains the battery and lets the thing in there move. Let go and you walk from memory. Hit a wall in the dark and it hears you. Get to the charger before the last bar runs out. Your score is whatever battery is left. Every maze is new, and there are ten levels.

## Running it

On a computer, install [LÖVE 11.5](https://love2d.org/) and run:

    love game

For a handheld with PortMaster, extract [dist/lastbar.zip](dist/lastbar.zip) into the `ports` folder, so that `Last Bar.sh` sits next to the other ports, then restart the menu. `./build.sh` makes the zip again from the source.

There is also a browser version: open `web/index.html`.

Tested on a PC and on an R36S with dArkOSen. Other firmwares haven't been tried yet, so reports are welcome.

## Controls

| Button | Keyboard | Action |
|--|--|--|
| D-pad or either stick | Arrows or WASD | Walk |
| Hold A, B, L1 or R1 | Hold Space | Light |
| X or Y on the title or pause screen | H | How to play |
| Start | Enter | Pause, skip a lesson |
| Left and right on the title or result screen | Left and right | Choose a level you have reached |

## Tests

    tests/run.sh /path/to/love
    tests/play.sh /path/to/love pictures

The first replays recorded games and checks the rules. The second plays the whole game by itself and saves pictures. It needs a screen, or `xvfb-run`.

## Licence

MIT, see [LICENSE](LICENSE). Other people's work is listed in [THIRD-PARTY.md](THIRD-PARTY.md).
