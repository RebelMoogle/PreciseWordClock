import QtQuick
import QtTest

TestCase {
    id: testCase
    name: "EuropeanPortugueseClock"

    function i18nc(context, text) {
        const portuguese = {
            "@item default font size": "Predefinição do sistema",
            "clock number 1": "uma",
            "clock number 2": "duas",
            "clock number 3": "três",
            "clock number 4": "quatro",
            "clock number 8": "oito",
            "clock number 9": "nove",
            "clock number 13": "treze",
            "clock number 14": "catorze",
            "clock number 16": "dezasseis",
            "clock number 17": "dezassete",
            "clock number 19": "dezanove",
            "clock number 21": "vinte e uma",
            "clock number 22": "vinte e duas",
            "clock number 29": "vinte e nove",
            "clock minute number 1": "um",
            "clock minute number 2": "dois",
            "clock minute number 21": "vinte e um",
            "clock minute number 22": "vinte e dois",
            "clock minute singular": "{number} minuto",
            "clock minute plural": "{number} minutos",
            "clock exact hour one": "uma",
            "clock hour singular": "É {number} hora",
            "clock hour plural": "São {number} horas",
            "clock exact midnight": "Meia-noite",
            "clock relative midnight": "São doze horas",
            "clock exact noon": "Meio-dia",
            "clock relative noon": "São doze horas",
            "clock template exact hour": "{current}",
            "clock template quarter after": "{current} e um quarto",
            "clock template half": "{current} e meia",
            "clock template half noon midnight": "{current} e meia",
            "clock template quarter before": "{next} menos um quarto",
            "clock template after": "{current} e {number}",
            "clock template before": "{next} menos {number}"
        }
        return portuguese[context] || text
    }

    function test_defaultFontSize() {
        const component = Qt.createComponent("../package/contents/ui/Strings.qml")
        compare(component.status, Component.Ready, component.errorString())
        const strings = createTemporaryObject(component, testCase)
        verify(strings !== null, component.errorString())
        compare(strings.defaultFontSize(), "Predefinição do sistema")
    }

    function test_wording_data() {
        return [
            { tag: "midnight", hour: 0, minute: 0, mode: false, expected: "Meia-noite" },
            { tag: "noon", hour: 12, minute: 0, mode: true, expected: "Meio-dia" },
            { tag: "one", hour: 1, minute: 0, mode: false, expected: "É uma hora" },
            { tag: "two", hour: 2, minute: 0, mode: false, expected: "São duas horas" },
            { tag: "afternoon one", hour: 13, minute: 0, mode: false, expected: "É uma hora" },
            { tag: "thirteen", hour: 13, minute: 0, mode: true, expected: "São treze horas" },
            { tag: "sixteen", hour: 16, minute: 0, mode: true, expected: "São dezasseis horas" },
            { tag: "seventeen", hour: 17, minute: 0, mode: true, expected: "São dezassete horas" },
            { tag: "nineteen", hour: 19, minute: 0, mode: true, expected: "São dezanove horas" },
            { tag: "twenty-one", hour: 21, minute: 0, mode: true, expected: "São vinte e uma horas" },
            { tag: "twenty-two", hour: 22, minute: 0, mode: true, expected: "São vinte e duas horas" },
            { tag: "quarter after one", hour: 1, minute: 15, mode: false, expected: "É uma hora e um quarto" },
            { tag: "quarter after three", hour: 3, minute: 15, mode: false, expected: "São três horas e um quarto" },
            { tag: "ordinary half", hour: 4, minute: 30, mode: false, expected: "São quatro horas e meia" },
            { tag: "half after midnight", hour: 0, minute: 30, mode: false, expected: "São doze horas e meia" },
            { tag: "quarter before noon", hour: 11, minute: 45, mode: false, expected: "São doze horas menos um quarto" },
            { tag: "quarter before one", hour: 12, minute: 45, mode: false, expected: "É uma hora menos um quarto" },
            { tag: "quarter before sixteen", hour: 15, minute: 45, mode: true, expected: "São dezasseis horas menos um quarto" },
            { tag: "one minute", hour: 2, minute: 1, mode: false, expected: "São duas horas e um minuto" },
            { tag: "two minutes", hour: 2, minute: 2, mode: false, expected: "São duas horas e dois minutos" },
            { tag: "sixteen minutes", hour: 3, minute: 16, mode: false, expected: "São três horas e dezasseis minutos" },
            { tag: "seventeen minutes", hour: 3, minute: 17, mode: false, expected: "São três horas e dezassete minutos" },
            { tag: "nineteen minutes", hour: 3, minute: 19, mode: false, expected: "São três horas e dezanove minutos" },
            { tag: "fourteen minutes before", hour: 3, minute: 46, mode: false, expected: "São quatro horas menos catorze minutos" },
            { tag: "twenty-one minutes", hour: 8, minute: 21, mode: false, expected: "São oito horas e vinte e um minutos" },
            { tag: "hour and minutes agree", hour: 22, minute: 22, mode: true, expected: "São vinte e duas horas e vinte e dois minutos" },
            { tag: "before one", hour: 12, minute: 59, mode: false, expected: "É uma hora menos um minuto" },
            { tag: "before midnight", hour: 23, minute: 58, mode: true, expected: "São doze horas menos dois minutos" },
            { tag: "before nine", hour: 8, minute: 31, mode: false, expected: "São nove horas menos vinte e nove minutos" }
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
