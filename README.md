# Console Select

One SDDM theme (Qt 6 / `sddm-greeter-qt6`) with twelve login styles inspired by
game console eras, switchable at the login screen:

PS1 · PS2 · PS3 · PS4 · PS5 · N64 · Xbox · Xbox 360 · Game Boy · Game Boy Color · NES · GameCube

All artwork is original: shapes, colours, motion and type only. No logos,
trademarks, console assets, fonts or sounds are used. Console names appear only
as plain descriptive text in the switcher. This project is not affiliated with
or endorsed by any console maker.

![All twelve styles](docs/screenshots/overview.jpg)

## Styles

Every backdrop is animated (a GPU shader); these are single frames at 2560×1440.

| | |
|---|---|
| **PS1**<br>![PS1](docs/screenshots/ps1.jpg) | **PS2**<br>![PS2](docs/screenshots/ps2.jpg) |
| **PS3**<br>![PS3](docs/screenshots/ps3.jpg) | **PS4**<br>![PS4](docs/screenshots/ps4.jpg) |
| **PS5**<br>![PS5](docs/screenshots/ps5.jpg) | **N64**<br>![N64](docs/screenshots/n64.jpg) |
| **Xbox**<br>![Xbox](docs/screenshots/xbox.jpg) | **Xbox 360**<br>![Xbox 360](docs/screenshots/x360.jpg) |
| **Game Boy**<br>![Game Boy](docs/screenshots/gb.jpg) | **Game Boy Color**<br>![Game Boy Color](docs/screenshots/gbc.jpg) |
| **NES**<br>![NES](docs/screenshots/nes.jpg) | **GameCube**<br>![GameCube](docs/screenshots/gc.jpg) |

The style switcher (F1):

![Style switcher](docs/screenshots/switcher.jpg)

## Install

    sudo ./install.sh

This copies `console-select/` to `/usr/share/sddm/themes/console-select` and
writes `/etc/sddm.conf.d/10-console-select.conf` (`[Theme] Current=console-select`).
Remove everything again with `sudo ./install.sh --uninstall`.

Requirements: `sddm` 0.21 with the Qt 6 greeter, `qt6-declarative`
(QtQuick, QtQuick.Effects, QtCore). Nothing is compiled on the target; the
shaders ship precompiled (`shaders/*.frag.qsb`, built with Qt 6.12 `qsb --qt6`).
If a shader cannot be loaded each style falls back to a flat backdrop.

Preview without logging out:

    sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/console-select

## Switching styles

| Key | Action |
| --- | --- |
| F1 | open / close the cartridge shelf (arrows choose, Enter inserts, Esc closes) |
| F2 / Shift+F2 | next / previous style directly |
| F3 | next user (also Up / Down in the password field) |
| F4 | next session |
| F5 | next keyboard layout (when more than one is configured) |
| Tab | move between buttons; Enter or Space activates |
| Esc | clear the password |

With the mouse: the pill in the bottom-left corner opens the shelf; click a
cartridge.

By default the style is shuffled: every time the login screen starts it shows
another one, each style once before any repeats. A style picked with F1/F2
applies for that moment only. With `shuffle=false` the last style picked is
remembered instead. Either way the state lives in
`/var/lib/sddm/.config/console-select.conf` (the greeter runs as the `sddm`
user).

## Settings (`console-select/theme.conf`)

- `shuffle` — `true` (default): another style at every start. `false`: keep
  the last one picked.
- `defaultStyle` — with `shuffle=false`, the style used until one is chosen:
  `ps1 ps2 ps3 ps4 ps5 n64 xbox x360 gb gbc nes gc`.
- `formScreen` — output that carries the login form (default `DP-2`). Other
  screens show the style's backdrop and clock. If that output is not connected
  SDDM's primary screen is used. If keyboard input ever lands on a backdrop
  screen, typing or clicking there brings the form up on it (in the same
  style). Output names follow the display server: with SDDM on X11 and the
  NVIDIA driver they are `xrandr` names such as `DP-0` or `HDMI-0`, which can
  differ from the Wayland names. Making the form's output primary in SDDM's
  Xsetup script (`xrandr --output DP-2 --primary`) gives it the keyboard at
  start.
- `defaultSession` — session preselected on first use (`plasma` = Plasma Wayland).
- `clock24` — `false` for a 12-hour clock.
- `uiScale` — size of the whole interface in every style (default `1.0`). The
  interface follows the screen height; raise this (for example `1.3`–`1.5`) for
  a bigger, TV-like look, lower it for a denser one. Backdrops are not affected.
- `ps5Tone` — `dark` (default) or `light` for the pearl version of the PS5 style.

After installing, edit `/usr/share/sddm/themes/console-select/theme.conf`, or
put overrides in `theme.conf.user` next to it.

## Layout

    console-select/
      Main.qml, Greeter.qml     shared logic: users, sessions, login, clock, persistence, switcher
      components/               behaviour-only building blocks (button, password field, avatar, pixel stage…)
      styles/                   one file per console style
      shaders/                  GLSL sources and compiled .qsb
      fonts/                    bundled fonts with their licences
    tools/                      preview harness, contact sheet and shader build scripts (not installed)

Rebuild shaders after editing a `.frag`: `tools/build-shaders.sh`.
Render previews in a private virtual KWin: `tools/preview.sh "<script>"` (see `tools/HarnessMain.qml`).

## Licences

Code and artwork: GPL-3.0-or-later (see `LICENSE`).
Fonts, each under the SIL Open Font License 1.1 (texts in `console-select/fonts/`):
Press Start 2P, Michroma, Oxanium, Outfit, Lilita One, Varela Round.

## Boot splash and boot menu

The start of the day in the same style: a Plymouth splash with a still ribbon
of light over a deep blue gradient and five quiet dots breathing in the
corner, and a Limine boot menu over the same scene. The splash is kept still
on purpose: Plymouth draws on the CPU for every connected output, so only the
dots are redrawn each frame. The login screen then rises out of black.

![Boot splash](docs/screenshots/boot-splash.jpg)

An encrypted disk asks for its passphrase in a floating field like the login
screen's, with the same Outfit type and a Caps Lock note. The scene is sized
for the main screen; other screens show its middle.

Install (each script backs up or remembers what it replaces):

    sudo plymouth/install.sh       # copies the theme, makes it the default, rebuilds the initramfs
    sudo limine/install.sh         # wallpaper + colours in limine.conf

`limine/install.sh` copies the wallpaper to `<ESP>/console-select/` and
changes only the global options at the top of `limine.conf` (between two
marker comments); boot entries are never touched and a dated backup is written
first. Options it replaces are commented out, not deleted. Undo with
`sudo plymouth/install.sh --uninstall` and `sudo limine/install.sh --uninstall`.

Preview the splash without rebooting: `plymouth/preview.sh /tmp/boot-preview`
(Xvfb, bubblewrap, ImageMagick and xdotool). After changing the artwork run
`plymouth/render.py` (numpy, Pillow); it redraws the images, the glyphs and
the Limine wallpaper.

    plymouth/console-select/    Plymouth script theme (installed)
    plymouth/render.py          draws its images and the Limine wallpaper
    limine/                     wallpaper, interface options, install script

## Plasma splash and lock screen (`plasma/`)

The same styles carry on after the login screen: a start-up splash while
Plasma loads, and the lock screen. Both are installed for the current user
only, without root:

    plasma/install.sh

- **Splash** — a Plasma global theme `console-select` that holds only a
  splash; nothing else of the global theme is applied. The style's backdrop
  rises out of black, the clock stays where it was, and a hairline in the
  style's colour fills as Plasma starts. It sets `ksplashrc [KSplash]
  Theme=console-select` and does not slow the login: the splash closes the
  moment the desktop is ready.
- **Lock screen** — the login form, with Unlock in place of Sign in and
  Switch user in place of the session choice; Sleep, keyboard layouts, F1/F2
  and the shelf work as on the login screen. The form appears on the screen
  that has the keyboard (`formScreen`, default `DP-2`, until one does); the
  others show the backdrop and clock. Since Plasma 6.5 the lock screen comes
  from the Plasma shell package rather than a global theme, so it is a small
  shell package `console-select.lockscreen` that contains only the lock
  screen. KWin is told to use it through a drop-in,
  `~/.config/systemd/user/plasma-kwin_wayland.service.d/console-select-lockscreen.conf`
  (`PLASMA_DEFAULT_SHELL`); plasmashell keeps its own shell. It takes effect
  at the next login. If it ever failed to load, the screen locker falls back
  to its built-in lock screen.

Both show the style the login screen showed. The login screen leaves it in
`/tmp/console-select-style.conf` (after reinstalling the SDDM theme with this
version); without it the lock screen shuffles through the styles on its own
(`~/.config/console-select-lock.conf`) and the splash repeats the last one.

Lock screen settings go in `~/.config/kscreenlockerrc` under
`[Greeter][LnF][General]`: `formScreen`, `shuffle`, `defaultStyle`, `clock24`,
`uiScale`, `ps5Tone`, with the same meaning as in `theme.conf`.

Try them without logging out or locking:

    ksplashqml --test --window console-select
    /usr/lib/kscreenlocker_greet --testing --shell console-select.lockscreen

`plasma/install.sh --uninstall` removes both and puts back the previous
splash setting (Breeze when none was set).
