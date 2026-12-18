# Serenity Studio for Windows

Write apps for HorizonOS on Windows, in **Serenity**, the small, friendly language of Serenity Studio.

![Serenity Studio](screenshots/studio.png)

- **Run (F5)** starts your app inside **openHorizon**, right on Windows: a modified openHorizon (its own grayscale desktop, its RAM disk and the same Serenity interpreter) opens in a window with your app running in it. Errors show in the output panel, and the editor jumps to the line.
- **Export app** makes a `.hzapp` file. Copy it to HorizonOS 2.0 and double-click it in Files. From a script: `SerenityStudio.exe --export app.ser App.hzapp "App name"`.
- **Examples:** Hello, Bouncing Ball, Clock, Paint and Snake.
- **Guide (F1):** the whole language on one page.

![Paint, running in openHorizon from Serenity Studio](screenshots/studio-run.png)

Serenity Studio is also built into HorizonOS 2.0, where Run starts your app directly on the system.

## Keys

| Key | What it does |
|---|---|
| F5 or Ctrl+R | Run in openHorizon |
| Esc | Stop the running app |
| Ctrl+N, Ctrl+O, Ctrl+S | New, open, save |
| F1 | The Serenity guide |
| Tab | Four spaces |

Enter keeps the line's indent, and adds a step after a line that opens a block (`on`, `func`, `if ... then`, `for`, `while`, `repeat`, `else`).

## Examples

[examples/](examples/) has the five examples as `.ser` files: Hello, Bouncing Ball, Clock, Paint and Snake. They are also in the Examples menu.

## How Run works

[openHorizon](https://github.com/NumberizeGaming/openHorizon) normally runs on a PC (or a virtual machine). For Studio, some of its source files are built for Windows with `-DOH_HOSTED`. Copies of them are in [openhorizon/](openhorizon/):

- `shell/gui.c`: the desktop, windows, Files and the Serenity app window;
- `kernel/fs.c` and `lib.c`: the RAM disk, memory and text.

The language itself is in [serenity/](serenity/), the same interpreter HorizonOS and openHorizon use. `src/ohhost.c` stands in for the hardware: Windows provides the screen (an 800x600 picture), the mouse, the keyboard, the clock and the beeper. Your program is copied to the RAM disk as `R:\<name>.ser` and opened, just as `gui run R:\<name>.ser` would on openHorizon. Apps that `save()` keep their data on the RAM disk until Studio closes.

The 8x16 text font is drawn at startup from Windows' own Consolas, since on a PC it comes from the BIOS.

## Build it

You need only [Zig](https://ziglang.org), used as the C compiler:

```powershell
.\build.ps1 -Zig C:\path\to\zig.exe
```

`src/hzapp.h` (the HorizonOS app format, from the App Store SDK) and `src/serenity-runtime.hzapp` (the HorizonOS app that Export app fills in, built by HorizonOS 2.0) come with it.

The result is `SerenityStudio.exe`, a single 32-bit Windows program with nothing to install.

## Licence

MIT, like openHorizon. See [LICENSE](LICENSE).
