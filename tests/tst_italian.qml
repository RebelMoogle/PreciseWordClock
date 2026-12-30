import QtQuick
import QtTest

TestCase {
    id: testCase
    name: "ItalianClock"

    function i18nc(context, text) {
        const italian = {
            "@item default font size": "Predefinito di sistema",
            "clock number 1": "una",
            "clock number 2": "due",
            "clock number 3": "tre",
            "clock number 4": "quattro",
            "clock number 11": "undici",
            "clock number 13": "tredici",
            "clock number 21": "ventuno",
            "clock number 22": "ventidue",
            "clock number 23": "ventitré",
            "clock number 29": "ventinove",
            "clock minute number 1": "un",
            "clock minute number 2": "due",
            "clock minute number 21": "ventuno",
            "clock minute number 22": "ventidue",
            "clock minute singular": "{number} minuto",
            "clock minute plural": "{number} minuti",
            "clock exact hour one": "una",
            "clock hour singular": "È l'{number}",
            "clock hour plural": "Sono le {number}",
            "clock exact midnight": "Mezzanotte",
            "clock relative midnight": "Sono le dodici",
            "clock exact noon": "Mezzogiorno",
            "clock relative noon": "Sono le dodici",
            "clock template exact hour": "{current}",
            "clock template quarter after": "{current} e un quarto",
            "clock template half": "{current} e mezza",
            "clock template half noon midnight": "{current} e mezza",
            "clock template quarter before": "{next} meno un quarto",
            "clock template after": "{current} e {number}",
            "clock template before": "{next} meno {number}"
        }
        return italian[context] || text
    }

    function test_defaultFontSize() {
        const component = Qt.createComponent("../package/contents/ui/Strings.qml")
        compare(component.status, Component.Ready, component.errorString())
        const strings = createTemporaryObject(component, testCase)
        verify(strings !== null, component.errorString())
        compare(strings.defaultFontSize(), "Predefinito di sistema")
    }

    function test_wording_data() {
        return [
            { tag: "midnight", hour: 0, minute: 0, mode: false, expected: "Mezzanotte" },
            { tag: "noon", hour: 12, minute: 0, mode: true, expected: "Mezzogiorno" },
            { tag: "one", hour: 1, minute: 0, mode: false, expected: "È l'una" },
            { tag: "two", hour: 2, minute: 0, mode: false, expected: "Sono le due" },
            { tag: "afternoon one", hour: 13, minute: 0, mode: false, expected: "È l'una" },
            { tag: "thirteen", hour: 13, minute: 0, mode: true, expected: "Sono le tredici" },
            { tag: "twenty-one", hour: 21, minute: 0, mode: true, expected: "Sono le ventuno" },
            { tag: "twenty-three", hour: 23, minute: 0, mode: true, expected: "Sono le ventitré" },
            { tag: "quarter after one", hour: 1, minute: 15, mode: false, expected: "È l'una e un quarto" },
            { tag: "half after two", hour: 2, minute: 30, mode: false, expected: "Sono le due e mezza" },
            { tag: "half after midnight", hour: 0, minute: 30, mode: false, expected: "Sono le dodici e mezza" },
            { tag: "half after noon", hour: 12, minute: 30, mode: true, expected: "Sono le dodici e mezza" },
            { tag: "quarter before noon", hour: 11, minute: 45, mode: false, expected: "Sono le dodici meno un quarto" },
            { tag: "quarter before one", hour: 12, minute: 45, mode: false, expected: "È l'una meno un quarto" },
            { tag: "quarter before thirteen", hour: 12, minute: 45, mode: true, expected: "Sono le tredici meno un quarto" },
            { tag: "one minute", hour: 2, minute: 1, mode: false, expected: "Sono le due e un minuto" },
            { tag: "two minutes", hour: 2, minute: 2, mode: false, expected: "Sono le due e due minuti" },
            { tag: "twenty-one minutes", hour: 1, minute: 21, mode: false, expected: "È l'una e ventuno minuti" },
            { tag: "twenty-two minutes", hour: 22, minute: 22, mode: true, expected: "Sono le ventidue e ventidue minuti" },
            { tag: "twenty-three minutes", hour: 3, minute: 23, mode: false, expected: "Sono le tre e ventitré minuti" },
            { tag: "before one", hour: 12, minute: 59, mode: false, expected: "È l'una meno un minuto" },
            { tag: "before midnight", hour: 23, minute: 58, mode: true, expected: "Sono le dodici meno due minuti" },
            { tag: "before four", hour: 3, minute: 31, mode: false, expected: "Sono le quattro meno ventinove minuti" }
        ]
    }

    function test_wording(data) {
        const component = Qt.createComponent("../package/contents/ui/ClockFormatter.qml")
        compare(component.status, Component.Ready, component.errorString())
        const formatter = createTemporaryObject(component, testCase)
        verify(formatter !== null, component.errorString())
        compare(formatter.timeInWords(new Date(2026, 0, 1, data.hour, data.minute), data.mode), data.expected)
    }
}
