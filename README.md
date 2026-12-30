# Rampie

An overlay with two pies, one for memory and one for CPU, that shows which apps are using them and lets you stop those apps. macOS only, written in [Blood](https://github.com/anomalyco/blood).

## Use

Build and open it:

    tools/bundle.sh
    open build/Rampie.app

- `⌥⌘M` shows or hides the overlay from anywhere. It has no Dock icon.
- Hover over a slice or row to select an app in both pies and the list. Click to keep it selected.
- The RAM and CPU buttons order the list. An app keeps its colour while it is on show.
- **Kill** asks the app to quit, so it can save first. If it is still running after 4 seconds, the button changes to force it.
- Drag the background to move the overlay.
- Right-click for a menu: **Stay on Top**, **Minimise** and **Quit Rampie**.
- `Esc` hides it. `⌘Q` quits Rampie when the overlay has focus.

Percentages are shares of the pie. Apps' memory can add up to more than the "used" figure because macOS compresses some of it. The list shows the apps that take the biggest share of either memory or CPU. "Other" holds the rest and anything macOS won't let Rampie read. "macOS" is the system's own processes. Neither can be killed.

## Settings

`~/.config/rampie/config.json`, read at launch:

    { "theme": "minimal", "shortcut": "cmd+opt+m", "every": 2, "on_top": true }

`every` is the number of seconds between readings. Changing the theme in the overlay saves it here.

## Themes

`minimal`, `aluminotic` and `knine` are in `themes/`. To add one, put a folder with a `theme.json` in `~/.config/rampie/themes/`. A folder named after a built-in theme replaces it. The fields are described in `theme.blood`. Positions are in the art's pixels, and `scale` sets the size on screen.

Check a theme with made-up numbers:

    build/Rampie.app/Contents/MacOS/rampie --picture knine out.png cpu Xcode

`tools/cutout.py` removes the flat background from a piece of shell art.

## Development

    blood test
    blood check

## Credits

Aluminotic and K-Nine are inspired by the K-Jöfol skins of those names. Their art was generated for this project. The fonts, Doto and VT323, are under the SIL Open Font License; the licence is beside each font.
