import QtQuick
import QtTest

TestCase {
    id: testCase
    name: "SpanishClock"

    function i18nc(context, text) {
        const spanish = {
            "clock number 1": "una",
            "clock number 2": "dos",
            "clock number 4": "cuatro",
            "clock number 8": "ocho",
            "clock number 9": "nueve",
            "clock number 13": "trece",
            "clock number 16": "dieciséis",
            "clock number 21": "veintiuna",
            "clock number 29": "veintinueve",
            "clock minute number 1": "un",
            "clock minute number 2": "dos",
            "clock minute number 21": "veintiún",
            "clock minute number 22": "veintidós",
            "clock minute singular": "{number} minuto",
            "clock minute plural": "{number} minutos",
            "clock exact hour one": "una",
            "clock hour singular": "Es la {number}",
            "clock hour plural": "Son las {number}",
            "clock exact midnight": "Medianoche",
            "clock relative midnight": "Son las doce",
            "clock exact noon": "Mediodía",
            "clock relative noon": "Son las doce",
            "clock template exact hour": "{current}",
            "clock template quarter after": "{current} y cuarto",
            "clock template half": "{current} y media",
            "clock template half noon midnight": "{current} y media",
            "clock template quarter before": "{next} menos cuarto",
            "clock template after": "{current} y {number}",
            "clock template before": "{next} menos {number}"
        }
        return spanish[context] || text
    }

    function test_stringProvider() {
        const component = Qt.createComponent("../package/contents/ui/Strings.qml")
        compare(component.status, Component.Ready, component.errorString())
        const strings = createTemporaryObject(component, testCase)
        verify(strings !== null, component.errorString())
        compare(strings.minuteText(1), "un minuto")
        compare(strings.minuteText(21), "veintiún minutos")
        compare(strings.hourText(1, false, true), "Es la una")
        compare(strings.hourText(13, true, true), "Son las trece")
        compare(strings.hourText(12, false, true), "Mediodía")
        compare(strings.hourText(12, false, false), "Son las doce")
    }

    function test_wording_data() {
        return [
            { tag: "midnight", hour: 0, minute: 0, mode: false, expected: "Medianoche" },
            { tag: "noon", hour: 12, minute: 0, mode: true, expected: "Mediodía" },
            { tag: "one", hour: 1, minute: 0, mode: false, expected: "Es la una" },
            { tag: "afternoon one", hour: 13, minute: 0, mode: false, expected: "Es la una" },
            { tag: "thirteen", hour: 13, minute: 0, mode: true, expected: "Son las trece" },
            { tag: "twenty-one", hour: 21, minute: 0, mode: true, expected: "Son las veintiuna" },
            { tag: "quarter after one", hour: 1, minute: 15, mode: false, expected: "Es la una y cuarto" },
            { tag: "half after four", hour: 4, minute: 30, mode: false, expected: "Son las cuatro y media" },
            { tag: "half after noon", hour: 12, minute: 30, mode: true, expected: "Son las doce y media" },
            { tag: "quarter before noon", hour: 11, minute: 45, mode: false, expected: "Son las doce menos cuarto" },
            { tag: "quarter before one", hour: 12, minute: 45, mode: false, expected: "Es la una menos cuarto" },
            { tag: "quarter before sixteen", hour: 15, minute: 45, mode: true, expected: "Son las dieciséis menos cuarto" },
            { tag: "one minute", hour: 4, minute: 1, mode: false, expected: "Son las cuatro y un minuto" },
            { tag: "two minutes", hour: 4, minute: 2, mode: false, expected: "Son las cuatro y dos minutos" },
            { tag: "twenty-one minutes", hour: 8, minute: 21, mode: false, expected: "Son las ocho y veintiún minutos" },
            { tag: "twenty-two minutes", hour: 8, minute: 22, mode: false, expected: "Son las ocho y veintidós minutos" },
            { tag: "hour and minutes agree", hour: 21, minute: 21, mode: true, expected: "Son las veintiuna y veintiún minutos" },
            { tag: "before one", hour: 12, minute: 59, mode: false, expected: "Es la una menos un minuto" },
            { tag: "before midnight", hour: 23, minute: 59, mode: true, expected: "Son las doce menos un minuto" },
            { tag: "before nine", hour: 8, minute: 31, mode: false, expected: "Son las nueve menos veintinueve minutos" }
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
