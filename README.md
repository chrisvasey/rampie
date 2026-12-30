# Rampie

See which apps are using your Mac's memory and CPU, and stop the ones you don't want. Rampie is a small overlay you bring up with a shortcut, with one pie for memory, one for CPU, and themes inspired by old Winamp skins.

> [!NOTE]
> I built Rampie and its themes for myself, to try out the [Blood](https://github.com/anomalyco/blood) programming language.

![The Minimal theme: a RAM pie and a CPU pie beside a list of apps, with Xcode selected and a Kill button](docs/minimal.png)

The pictures of the themes use made-up numbers.

## Themes

| Aluminotic | K-Nine |
|---|---|
| ![The Aluminotic theme: black chrome with red dot-matrix text](docs/aluminotic.png) | ![The K-Nine theme: brushed metal with amber screens](docs/knine.png) |

Minimal is the default. To switch, right-click Rampie and choose one under **Theme**. The buttons do it too: **Theme** in Minimal, ◀ ▶ in Aluminotic and ▲ in K-Nine.

## Install

You need a Mac with macOS 15 or later and [Blood](https://github.com/anomalyco/blood), the language Rampie is written in.

    tools/bundle.sh
    open build/Rampie.app

Move `build/Rampie.app` to Applications if you want to keep it. Rampie has no Dock icon and doesn't start at login by itself.

## Use

| To | Do this |
|---|---|
| Show or hide Rampie | Press `⌥⌘M` in any app |
| Select an app | Hover over a slice or a row; click to keep it selected |
| See the smaller apps | Click **Other** for the next page, and **Back** to return |
| Stop the selected app | Press **Kill** |
| Order the list by memory or CPU | Press the RAM or CPU button |
| Freeze the numbers | Press Pause, or ❚❚ |
| Move Rampie | Drag its background |
| Hide it | Press `Esc`, Hide or ✕ |
| Minimise it to the Dock | Press — in Aluminotic, or right-click it |
| Change the theme, keep it above other windows, minimise it or quit | Right-click it |

<img src="docs/menu.png" width="204" alt="The right-click menu: Stay on Top, Theme, Minimise and Quit Rampie">

**Kill** asks the app to quit first, so it can offer to save. If it is still running after 4 seconds, the button changes to force it. Processes are grouped by app, so killing `node` stops everything of yours called `node`.

### Reading the numbers

- A percentage is a share of all the memory or CPU in use. A slice shows one only when there is room.
- The list has the apps with the biggest share of either memory or CPU.
- "Other" is everything else, including what macOS won't let Rampie read. The number after it is how many more apps it can show. When you open it, the pies show only what was in it, but the percentages keep their meaning.
- "macOS" is the system's own processes. Neither "macOS" nor "Other" can be killed.
- The apps' memory can add up to more than the total in use, because macOS compresses some of it.

## Settings

Settings are in `~/.config/rampie/config.json`, which Rampie reads when it starts. Every setting is optional.

```json
{
  "theme": "minimal",
  "shortcut": "cmd+opt+m",
  "every": 2,
  "on_top": true
}
```

`every` is the number of seconds between readings. Rampie saves `theme` and `on_top` itself when you change them.

`⌥⌘M` normally minimises all of an app's windows. Rampie takes it over while it is running, unless you change `shortcut`.

## Make a theme

A theme is a folder with a `theme.json`, and a picture and a font if you want them. Put it in `~/.config/rampie/themes/`, and it appears in the menu the next time Rampie starts. A folder named after a built-in theme replaces it.

Start from a copy of one in [`themes/`](themes). [`src/theme.blood`](src/theme.blood) describes every field. Positions are in the picture's pixels, and `scale` sets the size on screen.

Draw a theme to a file, with made-up numbers, to check it:

    build/Rampie.app/Contents/MacOS/rampie --picture knine out.png cpu Xcode

If a theme has a mistake, Rampie skips it and says why. To see the message, run `build/Rampie.app/Contents/MacOS/rampie` in a terminal.

## Work on it

    blood check
    blood test

| | |
|---|---|
| `src/model.blood`, `src/pie.blood` | Grouping processes into apps, and pie geometry |
| `src/app.blood` | State, and what each action does to it |
| `src/view.blood`, `src/theme.blood` | Drawing, and the theme format |
| `src/mac.blood`, `native/mac.m` | Everything that talks to macOS |
| `src/main.blood` | Start-up and the main loop |
| `art/`, `tools/cutout.py` | The skins' original art, and the script that cuts out its background |

## Licence and credits

Rampie is under the [MIT licence](LICENSE). The fonts have their own: [Doto](themes/aluminotic/Doto-OFL.txt) and [VT323](themes/knine/VT323-OFL.txt) are under the SIL Open Font License.

Aluminotic and K-Nine are inspired by the K-Jöfol skins of those names. Their art was generated for this project.
