import QtQuick

QtObject {
    readonly property var numberWords: ({
        1: () => i18nc("clock number 1", "One"),
        2: () => i18nc("clock number 2", "Two"),
        3: () => i18nc("clock number 3", "Three"),
        4: () => i18nc("clock number 4", "Four"),
        5: () => i18nc("clock number 5", "Five"),
        6: () => i18nc("clock number 6", "Six"),
        7: () => i18nc("clock number 7", "Seven"),
        8: () => i18nc("clock number 8", "Eight"),
        9: () => i18nc("clock number 9", "Nine"),
        10: () => i18nc("clock number 10", "Ten"),
        11: () => i18nc("clock number 11", "Eleven"),
        12: () => i18nc("clock number 12", "Twelve"),
        13: () => i18nc("clock number 13", "Thirteen"),
        14: () => i18nc("clock number 14", "Fourteen"),
        15: () => i18nc("clock number 15", "Fifteen"),
        16: () => i18nc("clock number 16", "Sixteen"),
        17: () => i18nc("clock number 17", "Seventeen"),
        18: () => i18nc("clock number 18", "Eighteen"),
        19: () => i18nc("clock number 19", "Nineteen"),
        20: () => i18nc("clock number 20", "Twenty"),
        21: () => i18nc("clock number 21", "Twenty-One"),
        22: () => i18nc("clock number 22", "Twenty-Two"),
        23: () => i18nc("clock number 23", "Twenty-Three"),
        24: () => i18nc("clock number 24", "Twenty-Four"),
        25: () => i18nc("clock number 25", "Twenty-Five"),
        26: () => i18nc("clock number 26", "Twenty-Six"),
        27: () => i18nc("clock number 27", "Twenty-Seven"),
        28: () => i18nc("clock number 28", "Twenty-Eight"),
        29: () => i18nc("clock number 29", "Twenty-Nine"),
    })

    function number(value) {
        const translate = numberWords[value];
        if (!translate)
            throw new RangeError("Invalid clock number");
        return translate();
    }

    function exactMidnight() { return i18nc("clock exact midnight", "Midnight"); }
    function relativeMidnight() { return i18nc("clock relative midnight", "Midnight"); }
    function exactNoon() { return i18nc("clock exact noon", "Noon"); }
    function relativeNoon() { return i18nc("clock relative noon", "Noon"); }
    function exactOne() { return i18nc("clock exact hour one", "One"); }

    function singularHour() {
        // i18n: {number} is the hour word for one; include a unit if needed.
        return i18nc("clock hour singular", "{number}");
    }
    function pluralHour() {
        // i18n: {number} is an hour word greater than one; include a unit if needed.
        return i18nc("clock hour plural", "{number}");
    }
    function exactHour() {
        // i18n: {current} is the exact hour.
        return i18nc("clock template exact hour", "{current} o'Clock");
    }
    function quarterAfter() {
        // i18n: {current} and {next} are hour words; choose the appropriate hour.
        return i18nc("clock template quarter after", "Quarter after {current}");
    }
    function half() {
        // i18n: {current} and {next} are hour words; choose the appropriate hour.
        return i18nc("clock template half", "Half past {current}");
    }
    function halfNoonMidnight() {
        // i18n: The current hour is noon or midnight; {next} is the following hour.
        return i18nc("clock template half noon midnight", "Half past {current}");
    }
    function quarterBefore() {
        // i18n: {current} and {next} are hour words; choose the appropriate hour.
        return i18nc("clock template quarter before", "Quarter 'til {next}");
    }
    function after() {
        // i18n: {number} is the minute distance; {current} and {next} are hour words.
        return i18nc("clock template after", "{number} after {current}");
    }
    function before() {
        // i18n: {number} is the minute distance; {current} and {next} are hour words.
        return i18nc("clock template before", "{number} 'til {next}");
    }

    function appearance() { return i18nc("@title configuration page", "Appearance"); }
    function timeFormatLabel() { return i18nc("@label clock hour format", "Time format:"); }
    function use24Hour() { return i18nc("@option:check clock hour format", "Use 24-hour time"); }
    function backgroundLabel() { return i18nc("@label widget background", "Background:"); }
    function showBackground() { return i18nc("@option:check widget background", "Show widget background"); }
    function fontLabel() { return i18nc("@label clock font", "Font:"); }
    function defaultFontFamily() { return i18nc("@item default font family", "System default"); }
    function resetFont() { return i18nc("@action reset font settings", "Use system default"); }
    function fontSizeLabel() { return i18nc("@label clock font size", "Font size:"); }
    function defaultFontSize() { return i18nc("@item default font size", "System default"); }
    function textColorLabel() { return i18nc("@label clock text color", "Text color:"); }
    function useSystemColor() { return i18nc("@option:check use theme text color", "Use system color"); }
    function customTextColorLabel() { return i18nc("@label custom clock text color", "Custom text color:"); }
    function shadowLabel() { return i18nc("@label clock text shadow", "Shadow:"); }
    function showShadow() { return i18nc("@option:check text shadow", "Show text shadow"); }
    function shadowColorLabel() { return i18nc("@label text shadow color", "Shadow color:"); }
    function shadowOffsetXLabel() { return i18nc("@label horizontal shadow displacement in pixels", "Shadow horizontal offset (px):"); }
    function shadowOffsetYLabel() { return i18nc("@label vertical shadow displacement in pixels", "Shadow vertical offset (px):"); }
    function shadowSoftnessLabel() { return i18nc("@label text shadow softness", "Shadow softness:"); }
    function shadowPercentage(value) { return i18nc("@info:tooltip shadow softness percentage; %1 is the value", "%1%", value); }
    function chooseFont() { return i18nc("@title:window font selection dialog", "Choose a font"); }
}
