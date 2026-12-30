import QtQuick
import QtTest

TestCase {
    id: testCase
    name: "FrenchClock"

    function i18nc(context, text) {
        const french = {
            "clock number 1": "une",
            "clock number 2": "deux",
            "clock number 4": "quatre",
            "clock number 8": "huit",
            "clock number 9": "neuf",
            "clock number 13": "treize",
            "clock number 16": "seize",
            "clock number 21": "vingt et une",
            "clock number 23": "vingt-trois",
            "clock number 29": "vingt-neuf",
            "clock exact hour one": "une",
            "clock hour singular": "{number} heure",
            "clock hour plural": "{number} heures",
            "clock exact midnight": "Minuit",
            "clock relative midnight": "minuit",
            "clock exact noon": "Midi",
            "clock relative noon": "midi",
            "clock template exact hour": "Il est {current}",
            "clock template quarter after": "Il est {current} et quart",
            "clock template half": "Il est {current} et demie",
            "clock template half noon midnight": "Il est {current} et demi",
            "clock template quarter before": "Il est {next} moins le quart",
            "clock template after": "Il est {current} {number}",
            "clock template before": "Il est {next} moins {number}"
        }
        return french[context] || text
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

    function test_wording_data() {
        return [
            { tag: "midnight", hour: 0, minute: 0, mode: false, expected: "Minuit" },
            { tag: "noon", hour: 12, minute: 0, mode: true, expected: "Midi" },
            { tag: "one", hour: 1, minute: 0, mode: false, expected: "Il est une heure" },
            { tag: "afternoon one", hour: 13, minute: 0, mode: false, expected: "Il est une heure" },
            { tag: "thirteen", hour: 13, minute: 0, mode: true, expected: "Il est treize heures" },
            { tag: "twenty-one", hour: 21, minute: 0, mode: true, expected: "Il est vingt et une heures" },
            { tag: "quarter after", hour: 1, minute: 15, mode: false, expected: "Il est une heure et quart" },
            { tag: "ordinary half", hour: 4, minute: 30, mode: false, expected: "Il est quatre heures et demie" },
            { tag: "half after midnight", hour: 0, minute: 30, mode: false, expected: "Il est minuit et demi" },
            { tag: "half after noon", hour: 12, minute: 30, mode: true, expected: "Il est midi et demi" },
            { tag: "quarter before noon", hour: 11, minute: 45, mode: false, expected: "Il est midi moins le quart" },
            { tag: "quarter before four", hour: 15, minute: 45, mode: false, expected: "Il est quatre heures moins le quart" },
            { tag: "quarter before sixteen", hour: 15, minute: 45, mode: true, expected: "Il est seize heures moins le quart" },
            { tag: "one minute", hour: 4, minute: 1, mode: false, expected: "Il est quatre heures une" },
            { tag: "twenty-one minutes", hour: 8, minute: 21, mode: false, expected: "Il est huit heures vingt et une" },
            { tag: "before one", hour: 12, minute: 59, mode: false, expected: "Il est une heure moins une" },
            { tag: "before midnight", hour: 23, minute: 59, mode: true, expected: "Il est minuit moins une" },
            { tag: "before nine", hour: 8, minute: 31, mode: false, expected: "Il est neuf heures moins vingt-neuf" }
        ]
    }

    function test_wording(data) {
        const settings = createTemporaryObject(settingsComponent, testCase)
        const component = Qt.createComponent("../package/contents/ui/main.qml")
        compare(component.status, Component.Ready, component.errorString())
        const clock = createTemporaryObject(component, testCase, { config: settings, formFactor: 0 })
        verify(clock !== null, component.errorString())
        compare(clock.timeInWords(new Date(2026, 0, 1, data.hour, data.minute), data.mode), data.expected)
    }
}
