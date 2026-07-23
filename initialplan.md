# Creating a Word Clock Widget for KDE Plasma 6

A **QML-only Plasma 6 plasmoid** is the ideal starting point for a word clock. The widget only needs to display text and run a small amount of custom JavaScript to convert the current time into words, so there is no need for C++.

---

# Recommended Project Structure

Start with the smallest possible widget:

```text
word-clock/
└── package/
    ├── metadata.json
    └── contents/
        └── ui/
            └── main.qml
```

As the project grows, I'd recommend splitting the formatting logic from the UI:

```text
word-clock/
└── package/
    ├── metadata.json
    └── contents/
        └── ui/
            ├── main.qml
            ├── WordClock.qml
            └── TimeFormatter.js
```

### Responsibilities

- **main.qml**
  - Creates the widget
  - Handles Plasma integration
  - Starts the timer
  - Passes the current time to the formatter

- **WordClock.qml**
  - Displays the formatted text
  - Handles layout and scaling
  - Supports both desktop and panel modes

- **TimeFormatter.js**
  - Contains all word-clock logic
  - Converts a JavaScript `Date` into text
  - Easy to unit test and extend

---

# metadata.json

A minimal Plasma 6 metadata file:

```json
{
    "KPlugin": {
        "Authors": [
            {
                "Name": "John McLaughlin"
            }
        ],
        "Category": "Date and Time",
        "Description": "Displays the current time in words",
        "Icon": "clock",
        "Id": "com.example.wordclock",
        "Name": "Word Clock",
        "Version": "0.1"
    },
    "X-Plasma-API-Minimum-Version": "6.0",
    "KPackageStructure": "Plasma/Applet"
}
```

---

# Basic main.qml

```qml
import QtQuick
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    preferredRepresentation: fullRepresentation

    property date currentTime: new Date()

    function timeInWords(date) {
        const hour = date.getHours()
        const minute = date.getMinutes()

        // Replace with custom formatter
        return `${hour}:${minute.toString().padStart(2, "0")}`
    }

    Timer {
        interval: 1000
        running: true
        repeat: true

        onTriggered: root.currentTime = new Date()
    }

    fullRepresentation: PlasmaComponents.Label {
        text: root.timeInWords(root.currentTime)

        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
```

For a prototype, using a simple `Timer` is perfectly acceptable.

Later, it can be replaced with Plasma's shared time source so updates occur exactly on minute boundaries.

---

# Development Workflow

Install the Plasma SDK (package name varies by distribution but is usually `plasma-sdk`).

Useful tools include:

- `plasmoidviewer`
- Theme Explorer
- Icon Explorer

---

## Test Without Installing

Run directly from the project folder:

```bash
plasmoidviewer -a package
```

Test as a panel widget:

```bash
plasmoidviewer -a package -l topedge -f horizontal
```

Test HiDPI scaling:

```bash
QT_SCALE_FACTOR=2 plasmoidviewer -a package
```

This avoids repeatedly installing and removing the widget during development.

---

## Installing

For development:

```text
~/.local/share/plasma/plasmoids/com.example.wordclock/
```

System-wide installation:

```text
/usr/share/plasma/plasmoids/
```

---

# Documentation

## 1. Plasma Widget Tutorial (Start Here)

https://develop.kde.org/docs/plasma/widget/setup/

Covers:

- package structure
- metadata.json
- main.qml
- widget representations
- sizing
- Plasma 6 requirements

---

## 2. Porting to Plasma 6

https://develop.kde.org/docs/plasma/widget/porting_kf6/

Even if you're starting from scratch, this explains all Plasma 6 conventions:

- JSON metadata
- unversioned QML imports
- PlasmoidItem
- API changes from Plasma 5

---

## 3. Plasma Widget Examples

https://develop.kde.org/docs/plasma/widget/examples/

Includes examples using the Plasma time source and references the Fuzzy Clock implementation.

---

## 4. Plasma QML API

https://develop.kde.org/docs/plasma/widget/plasma-qml-api/

Reference for:

- Plasma Components
- Labels
- Buttons
- Layouts
- Theme colors
- Icons
- Controls

---

## 5. Testing Widgets

https://develop.kde.org/docs/plasma/widget/testing/

Explains:

- plasmoidviewer
- testing layouts
- scaling
- development workflow

---

# Example Repositories

## Fuzzy Clock

Repository:

https://invent.kde.org/plasma/kdeplasma-addons

Search for:

```
applets/fuzzy-clock
```

This is probably the single best example for a word clock.

It demonstrates:

- receiving time updates
- converting time into readable language
- simple UI

---

## Digital Clock

Repository:

https://invent.kde.org/plasma/plasma-workspace

Location:

```
applets/digital-clock
```

Useful for learning:

- production-quality clock implementation
- panel sizing
- desktop mode
- time zones
- settings
- calendar integration

It's significantly more complex than a word clock but contains many useful implementation details.

---

## Other Example Widgets

The KDE documentation also points to examples like:

- Color Picker
- Fifteen Puzzle

These demonstrate modern Plasma 6 widget architecture and best practices.

---

# Suggested Architecture

```
main.qml
        │
        ▼
Timer → current Date
        │
        ▼
TimeFormatter.js
        │
        ▼
"It is twenty-five past four"
        │
        ▼
WordClock.qml
        │
        ▼
Display
```

This separation keeps:

- UI code clean
- formatting logic independent
- testing easier
- future localization straightforward

---

# Suggested Development Milestones

## Phase 1

- Create a basic plasmoid
- Display current time
- Verify desktop installation

---

## Phase 2

Replace digital time with:

```
Four o'clock
Twenty past four
Quarter to five
Half past six
```

---

## Phase 3

Improve typography

- custom font
- responsive scaling
- desktop vs panel layout

---

## Phase 4

Settings

- rounding mode
- 12/24 hour wording
- capitalization
- localization
- font size
- colors

---

## Phase 5

Replace the timer with Plasma's shared time source for perfectly synchronized updates.

---

# Notes

A word clock is one of the simpler Plasma widgets to build because it only needs to:

1. Obtain the current time.
2. Convert it into words.
3. Display a single text label.

Keeping the formatting logic entirely inside `TimeFormatter.js` will make the project much easier to maintain and expand. Features such as localization, alternate wording styles, and configurable rounding can be added without modifying the UI.
