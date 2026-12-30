import QtQuick

QtObject {
    id: formatter

    readonly property Strings strings: Strings {}

    function timeInWords(date, use24Hour) {
        const hour = date.getHours();
        const minute = date.getMinutes();
        if (minute === 0 && (hour === 0 || hour === 12))
            return formatter.strings.hourText(hour, use24Hour, true);

        const template = formatter.strings.clockTemplate(hour, minute);
        return template.replace(/\{(number|current|next)\}/g, function(token, which) {
            if (which === "number")
                return formatter.strings.minuteText(minute < 30 ? minute : 60 - minute);
            const target = which === "current" ? hour : (hour + 1) % 24;
            return formatter.strings.hourText(target, use24Hour, minute === 0 && which === "current");
        });
    }
}
