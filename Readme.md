# Word Clock — KDE Plasma 6 widget

Word Clock displays the current local time in English words, exact to the minute. I created it because my son complained that the [fuzzy clock](https://techbase.kde.org/Projects/Plasma/Plasmoids#Fuzzy_Clock) was “inaccurate”: when it showed “Quarter to Nine”, he would say “but it's 8:47!”. 

Examples of the current output:

<img width="110" height="44" alt="image" src="https://github.com/user-attachments/assets/7359a791-8cdb-4371-9076-29327c8c14cb" />
<img width="492" height="124" alt="image" src="https://github.com/user-attachments/assets/023d2932-7b9b-4e2c-8287-4731b83ae0de" />




| Local time | 12-hour mode (default) | 24-hour mode |
| --- | --- | --- |
| 00:00 | `Midnight` | `Midnight` |
| 08:00 | `Eight o'Clock` | `Eight o'Clock` |
| 08:15 | `Quarter after Eight` | `Quarter after Eight` |
| 08:30 | `Half past Eight` | `Half past Eight` |
| 08:47 | `Thirteen 'til Nine` | `Thirteen 'til Nine` |
| 11:45 | `Quarter 'til Noon` | `Quarter 'til Noon` |
| 12:00 | `Noon` | `Noon` |
| 13:00 | `One o'Clock` | `Thirteen o'Clock` |
| 15:45 | `Quarter 'til Four` | `Quarter 'til Sixteen` |
| 23:59 | `One 'til Midnight` | `One 'til Midnight` |

The widget reads the system's local time every second. It defaults to 12-hour wording without an AM/PM indicator; 24-hour wording is available in settings. Noon and midnight are named in both modes, including in phrases referring to those hours. Clock text is not translated. Text is rendered in Qt small caps: word initials are full-size capitals, while other letters and connecting words (`before`, `after`, `of`, `to`, `past`, `'til`, and the `o'` prefix) use smaller capitals. Hyphenated number components each receive an initial capital.

## Requirements

- KDE Plasma 6 (minimum API version 6.0) and its Qt 6 runtime.
- QML modules for Qt Quick Effects (for the drop shadow), Qt Quick, Qt Quick Controls, Qt Quick Dialogs, Qt Quick Layouts, Kirigami, Plasma Components, Plasma Plasmoid, and KDE KQuickControls.
- `kpackagetool6` to install or update the widget.
- For development: `plasmoidviewer` (typically supplied by Plasma SDK) and Qt 6 `qmllint`.

Distribution package names vary. Use the Plasma 6 / Qt 6 versions of these tools and modules. A graphical Plasma session is needed for normal use and visual testing.

Run the commands below from the repository root.

## Build and install

Check the [Releases](https://github.com/RebelMoogle/PreciseWordClock/releases) for a current `Plasmoid` that you can install through KDE Widgets directly ("Install Widget from Local File.")

If you want to build it yourself, you can do the following:
There is no compilation step, build system, or dependency download step. The `package/` directory is already the runnable Plasma package.

Install it for the current user:

```sh
kpackagetool6 --type Plasma/Applet --install ./package
```

If it is already installed, update it instead:

```sh
kpackagetool6 --type Plasma/Applet --upgrade ./package
```

These commands copy the package into the user's Plasma data directory, normally `~/.local/share/plasma/plasmoids/com.github.rebelmoogle.precisewordclock/`. Editing this checkout does not automatically update that installed copy.

To create a distributable `.plasmoid` archive, install the `zip` command and run:

```sh
(cd package && zip -r ../wordclock.plasmoid metadata.json contents)
```

The metadata and `contents/` must be at the archive root. Install the archive with:

```sh
kpackagetool6 --type Plasma/Applet --install ./wordclock.plasmoid
```

Use `--upgrade` instead of `--install` when replacing an existing installation.

## Run and configure

After installation, open Plasma's **Add Widgets** interface, search for **Word Clock**, and add it to the desktop or a panel.

Open the widget's configuration through its context menu. The **Appearance** page provides:

- A 24-hour time option, off by default; existing instances also use 12-hour wording until changed.
- An option to show or hide the widget's themed background (off by default). This does not change a panel's own background.
- Font family, weight, and italic through the font dialog. The reset button restores system defaults for family, size, weight, and italic.
- Font size from 0 to 200 points; 0 uses the system default.
- System text color or a custom text color, including transparency.
- Optional drop shadow and its color, horizontal/vertical offsets from −32 to +32 px, and a softness slider. Default offsets are +2 px in each direction and softness is 30%.

The defaults use the system font and text color, with the shadow disabled. Resize the widget as needed to fit longer phrases.

To remove the installed package:

```sh
kpackagetool6 --type Plasma/Applet --remove com.github.rebelmoogle.precisewordclock
```

## Development

Preview the checkout without installing it:

```sh
plasmoidviewer --applet "$PWD/package"
```

Close and reopen the viewer after edits so it reloads the QML. To try a horizontal panel layout:

```sh
plasmoidviewer --applet "$PWD/package" --formfactor horizontal --location bottomedge
```

For desktop testing, upgrade the installed package after editing, then remove and re-add the widget if the existing instance retains old code.

### Source layout

| Path | Purpose |
| --- | --- |
| `package/metadata.json` | Widget identity, version, description, and Plasma compatibility |
| `package/contents/ui/main.qml` | Number-to-word conversion, time phrasing, timer, and displayed label |
| `package/contents/ui/Appearance.js` | Word-initial casing for small-cap presentation |
| `package/contents/ui/configAppearance.qml` | Appearance settings UI |
| `package/contents/config/config.qml` | Registers the Appearance configuration page |
| `package/contents/config/main.xml` | Configuration keys, types, and defaults |

Keep the `cfg_` properties in the appearance page aligned with the keys in `main.xml`. The main widget accesses those settings through `Plasmoid.configuration`. Keep the package ID stable when updating an existing installation.

### Test and verify

Run the focused Qt Quick tests with the **Qt 6** `qmltestrunner` (requires Qt 6 Quick Test and the Plasma 6 QML modules). For example:

```sh
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests
```

The executable's location varies by distribution; use the Qt 6 path installed on your system. An unqualified `qmltestrunner` may select Qt 5 and report `Library import requires a version`.

These cover time wording and format switching, word initials, small-cap font updates, configuration controls, background hints, and panel layout hints. Combine these tests with static checks and a manual Plasma smoke test.

Lint the QML with Qt 6 tooling:

```sh
qmllint package/contents/ui/main.qml \
  package/contents/ui/configAppearance.qml \
  package/contents/config/config.qml
```

If the linter reports missing KDE imports, check that the development QML modules and import paths are available to your Qt 6 installation. Linting alone does not prove that the widget loads in Plasma.

Manual checks:

1. Start the preview and confirm the wording matches the current local time. Leave it open across a minute boundary and verify it updates.
2. Check exact-hour, quarter-hour, half-hour, before/after-half-hour, noon, and midnight wording against the examples above (the table shows wording before small-cap presentation). To exercise these without changing the system clock, temporarily pass a fixed local date such as `new Date(2026, 0, 1, 8, 47)` to `timeInWords()` in the label binding. Restore `root.currentTime` afterwards.
3. Open configuration and check the time format and background toggles, font selection/reset, weight, italic, explicit/default font size, system/custom text color, and shadow settings. Apply changes and verify the display, including that the time format persists after reopening configuration. Test offsets in both directions and check for clipped shadows at high softness.
4. Test the installed widget on the desktop and on horizontal and vertical panels, including beside other widgets. Check that changing the time text or shadow does not cause overlap. Log out and back in with the configured widget still present, then confirm its appearance settings persist. Removing and re-adding a widget can create a new instance with default settings.
5. Inspect viewer output for QML errors, and restore any temporary test edits before committing.

Packaging can also be checked without touching your installed widget by using a temporary data directory:

```sh
test_root=$(mktemp -d)
XDG_DATA_HOME="$test_root" kpackagetool6 --type Plasma/Applet --install ./package
XDG_DATA_HOME="$test_root" kpackagetool6 --type Plasma/Applet --upgrade ./package
XDG_DATA_HOME="$test_root" kpackagetool6 --type Plasma/Applet \
  --remove com.github.rebelmoogle.precisewordclock
rmdir "$test_root/plasma/plasmoids" "$test_root/plasma"
rmdir "$test_root"
```

A successful package check confirms installation/update/removal, not rendering or configuration behavior.
