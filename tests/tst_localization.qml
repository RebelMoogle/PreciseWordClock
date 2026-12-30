import QtQuick
import QtQuick.Controls as QQC2
import QtTest

TestCase {
    id: testCase
    name: "LocalizedClock"

    function i18nc(context, text, value) {
        const german = {
            "@title configuration page": "Erscheinungsbild",
            "@option:check clock hour format": "24-Stunden-Format verwenden",
            "@item default font size": "Systemstandard",
            "@info:tooltip shadow softness percentage; %1 is the value": "%1 %",
            "clock template exact hour": "{current} Uhr",
            "clock template quarter after": "Viertel nach {current}",
            "clock template half": "halb {next}",
            "clock template half noon midnight": "halb {next}",
            "clock template quarter before": "Viertel vor {next}",
            "clock template after": "{number} nach {current}",
            "clock template before": "{number} vor {next}",
            "clock exact hour one": "Ein",
            "clock number 1": "Eins",
            "clock minute number 1": "Eins",
            "clock minute number 2": "Zwei",
            "clock minute number 21": "Einundzwanzig",
            "clock minute number 22": "Zweiundzwanzig",
            "clock number 4": "Vier",
            "clock number 7": "Sieben",
            "clock number 9": "Neun",
            "clock number 13": "Dreizehn",
            "clock number 16": "Sechzehn",
            "clock number 29": "Neunundzwanzig",
            "clock relative midnight": "Zwölf",
            "clock relative noon": "Zwölf",
            "clock exact midnight": "Mitternacht",
            "clock exact noon": "Mittag"
        }
        const translated = german[context] || text
        return value === undefined ? translated : translated.replace("%1", value)
    }

    function findControl(item, predicate) {
        if (predicate(item))
            return item
        for (const child of item.children) {
            const found = findControl(child, predicate)
            if (found)
                return found
        }
        return null
    }

    function test_localizedSettings() {
        const component = Qt.createComponent("../package/contents/ui/configAppearance.qml")
        compare(component.status, Component.Ready, component.errorString())
        const page = createTemporaryObject(component, testCase)
        verify(page !== null, component.errorString())
        const format = findControl(page, item => item instanceof QQC2.CheckBox
            && item.text === "24-Stunden-Format verwenden")
        verify(format !== null)
        const size = findControl(page, item => item instanceof QQC2.SpinBox
            && item.from === 0 && item.to === 200)
        verify(size !== null)
        const locale = Qt.locale("de_DE")
        compare(size.textFromValue(0, locale), "Systemstandard")
        compare(size.valueFromText("Systemstandard", locale), 0)
        compare(size.valueFromText("12", locale), 12)
        const slider = findControl(page, item => item instanceof QQC2.Slider)
        verify(slider !== null)
        slider.value = 42
        compare(slider.QQC2.ToolTip.text, "42 %")
    }

    function test_localizedConfigurationCategory() {
        const component = Qt.createComponent("../package/contents/config/config.qml")
        compare(component.status, Component.Ready, component.errorString())
        const model = createTemporaryObject(component, testCase)
        verify(model !== null, component.errorString())
        compare(model.count, 1)
        compare(model.categories[0].name, "Erscheinungsbild")
        compare(model.categories[0].source, "configAppearance.qml")
    }

    Component {
        id: settingsComponent
        QtObject {
            property bool use24Hour: false
            property bool showBackground: false
            property bool shadowEnabled: false
            property int shadowBlur: 30
            property int shadowOffsetX: 2
            property int shadowOffsetY: 2
            property color shadowColor: "black"
            property bool useSystemTextColor: true
            property color textColor: "white"
            property string fontFamily: ""
            property int fontSize: 0
            property int fontWeight: Font.Normal
            property int fontItalic: -1
        }
    }

    function test_germanWording_data() {
        return [
            { tag: "exact one", hour: 1, minute: 0, mode: false, expected: "Ein Uhr" },
            { tag: "exact one in afternoon", hour: 13, minute: 0, mode: false, expected: "Ein Uhr" },
            { tag: "exact thirteen", hour: 13, minute: 0, mode: true, expected: "Dreizehn Uhr" },
            { tag: "half nine", hour: 8, minute: 30, mode: false, expected: "halb Neun" },
            { tag: "half twelve", hour: 11, minute: 30, mode: false, expected: "halb Zwölf" },
            { tag: "exact noon", hour: 12, minute: 0, mode: true, expected: "Mittag" },
            { tag: "exact midnight", hour: 0, minute: 0, mode: false, expected: "Mitternacht" },
            { tag: "after midnight", hour: 0, minute: 15, mode: false, expected: "Viertel nach Zwölf" },
            { tag: "before midnight", hour: 23, minute: 59, mode: true, expected: "Eins vor Zwölf" },
            { tag: "quarter before four", hour: 15, minute: 45, mode: false, expected: "Viertel vor Vier" },
            { tag: "quarter before sixteen", hour: 15, minute: 45, mode: true, expected: "Viertel vor Sechzehn" },
            { tag: "before one", hour: 12, minute: 30, mode: false, expected: "halb Eins" },
            { tag: "seven after four", hour: 4, minute: 7, mode: false, expected: "Sieben nach Vier" },
            { tag: "two after four", hour: 4, minute: 2, mode: false, expected: "Zwei nach Vier" },
            { tag: "twenty-one after four", hour: 4, minute: 21, mode: false, expected: "Einundzwanzig nach Vier" },
            { tag: "twenty-two after four", hour: 4, minute: 22, mode: false, expected: "Zweiundzwanzig nach Vier" },
            { tag: "thirteen before four", hour: 15, minute: 47, mode: false, expected: "Dreizehn vor Vier" },
            { tag: "twenty-nine before nine", hour: 8, minute: 31, mode: false, expected: "Neunundzwanzig vor Neun" }
        ]
    }

    function test_germanWording(data) {
        const settings = createTemporaryObject(settingsComponent, testCase)
        const component = Qt.createComponent("../package/contents/ui/main.qml")
        compare(component.status, Component.Ready, component.errorString())
        const clock = createTemporaryObject(component, testCase, { config: settings, formFactor: 0 })
        verify(clock !== null, component.errorString())
        compare(clock.formatter.timeInWords(new Date(2026, 0, 1, data.hour, data.minute), data.mode), data.expected)
    }

    function test_liveFormatAndSmallCaps() {
        const settings = createTemporaryObject(settingsComponent, testCase)
        const component = Qt.createComponent("../package/contents/ui/main.qml")
        compare(component.status, Component.Ready, component.errorString())
        const clock = createTemporaryObject(component, testCase, { config: settings, formFactor: 0 })
        verify(clock !== null, component.errorString())
        clock.currentTime = new Date(2026, 0, 1, 15, 45)
        const representation = clock.fullRepresentation.createObject(testCase)
        verify(representation !== null)
        const label = representation.children[0]
        tryCompare(label, "text", "Viertel vor Vier")
        compare(label.font.capitalization, Font.SmallCaps)
        settings.use24Hour = true
        tryCompare(label, "text", "Viertel vor Sechzehn")
        representation.destroy()
    }
}
