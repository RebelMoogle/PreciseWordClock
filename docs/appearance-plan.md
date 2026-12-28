# Appearance improvements plan

Status: implemented; live Plasma visual acceptance remains pending.

Implementation uses a 0–100 softness slider (mapped to Qt’s 0–1 shadow blur), offsets limited to −32…+32 px, and a 16 px maximum blur extent. Italic uses an integer setting: −1 follows the theme, 0 is upright, and 1 is italic. Focused Qt Quick tests cover casing; font persistence and shadow appearance still need live Plasma acceptance.

## Findings

- The font dialog saves only `selectedFont.family` and `selectedFont.pointSize`. Font weight is neither stored in the configuration schema nor applied by the clock label.
- The shadow currently uses `Text.Raised` and `styleColor`. This is a fixed text style without configurable offset or blur. It may be subtle, particularly with translucent black on dark backgrounds; the reported absence has not been reproduced in a live Plasma session.
- The clock currently displays mixed-case English strings. Qt's built-in small caps should be tried before introducing custom text formatting. An exact 2 pt reduction is not required.

## Proposed changes

### 1. Persist and apply font weight

Update `package/contents/config/main.xml`, `package/contents/ui/configAppearance.qml`, and `package/contents/ui/main.qml`:

- Add an integer `fontWeight` setting, with 0 meaning the system default.
- Persist italic as well, with a system-default state so an untouched or reset font follows the theme’s italic setting.
- Restore the effective weight and italic state when opening the font dialog.
- Save `selectedFont.weight` and `selectedFont.italic` when the dialog is accepted.
- Bind the displayed clock's `font.weight` to the configured weight, falling back to `Kirigami.Theme.defaultFont.weight`.
- Apply the selected weight and italic state to the clock label and font preview button.
- “Use system default” resets all four font choices: family, size, weight, and italic. Enable the reset button whenever any of those choices is overridden. Reset must restore theme-following behavior, rather than copying the current theme values into permanent overrides.

### 2. Replace the fixed text shadow

Replace `Text.Raised` with a `QtQuick.Effects.MultiEffect` drop shadow:

- Preserve the existing enabled and color settings.
- Add horizontal and vertical offset settings, allowing negative values.
- Add a blur/softness setting. The user chose blur only for the initial implementation (“blue” interpreted as a typo for “blur”).
- Suggested starting defaults: horizontal offset 2 px, vertical offset 2 px, and blur 0.3 on Qt's 0–1 scale. Keep shadow disabled by default.
- Label units clearly: offsets use pixels; font size uses points.
- Disable shadow controls when the shadow is disabled.
- Use a layer effect or equivalent source/effect arrangement that renders the text once.
- Reserve sufficient layout space and effect padding for blur and offsets so the shadow is not clipped.
- Keep the effect disabled when the shadow is off.

Literal shadow enlargement is separate from blur. Do not add a shadow-scale control unless that behavior is requested.

Verify that `QtQuick.Effects` is available on the target Plasma installation and document the runtime requirement.

### 3. Try Qt's built-in small caps

- Set `font.capitalization: Font.SmallCaps` on the clock label.
- Keep `timeInWords()` unchanged and add a presentation-only casing step before applying small caps.
- Capitalize each word’s initial except connecting words. For the current vocabulary, keep `after`, `to`, `past`, and the `o’`/`o'` prefix lowercase; also recognize `before` and `of` if they appear later.
- Treat hyphen-separated number components as words, for example `Twenty-One`. Render `o'Clock` with the connecting `o'` lowercase and the C uppercase.
- Do not uppercase the whole source string first: that would remove the lowercase distinction used for small caps.
- Let Qt and the selected font determine the small-cap size difference.
- Visually evaluate several fonts and sizes before considering any custom formatting.
- Do not introduce rich-text spans or an exact 2 pt reduction in this first implementation.

Examples of the intermediate text before Qt applies small caps: `Thirteen to Nine`, `Half past Eight`, `Twenty-One after Eight`, and `Eight o'Clock`. Qt renders all letters as capitals, with the uppercase initials full size and lowercase letters in smaller capitals. The connecting-word list and hyphen/apostrophe rules above are concrete implementation assumptions based on the user’s examples.

## Implementation order

1. Add the configuration keys and connect weight/italic persistence and complete font reset from dialog to label.
2. Apply built-in small caps and inspect the result.
3. Add the shadow controls and replace the raised-text style with the drop-shadow effect.
4. Verify the combined appearance and persistence in Plasma.
5. Update `Readme.md` with the final controls, defaults, and any new requirements.

Keep time wording, timer behavior, package identity, and unrelated existing changes intact.

## Verification

- Run QML linting and inspect runtime output for binding/import errors. Record unavailable checks rather than treating them as passing.
- Select normal and bold weights; Apply, reopen configuration, and restart the widget/session to verify persistence.
- Confirm system-font reset restores theme-following defaults for family, size, weight, and italic, including when only size or italic was overridden.
- Verify italic persists after Apply, reopening configuration, and restarting the widget/session.
- Check small caps with several font families and point sizes, including `Half past eight`, `o'clock`, and hyphenated numbers.
- Confirm small caps changes presentation without changing time-generation output. Verify connecting words stay in smaller capitals, word initials are full size, and hyphens/apostrophes follow the examples.
- Test shadow off/on using a high-contrast opaque color to establish visibility.
- Check positive and negative X/Y offsets, zero and maximum supported blur, transparency, and clipping near each edge.
- Check both desktop and narrow panel layouts, plus display scaling and light/dark themes where available.
- Confirm new settings persist and existing installations receive defaults without losing their saved appearance settings.

## References

- [Qt Text: capitalization and text styles](https://doc.qt.io/qt-6.8/qml-qtquick-text.html)
- [Qt MultiEffect: shadow properties and padding](https://doc.qt.io/qt-6.8/qml-qtquick-effects-multieffect.html)
