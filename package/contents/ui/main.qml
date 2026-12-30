pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property date currentTime: new Date()
    readonly property var applet: root.Plasmoid
    readonly property var config: root.applet.configuration
    readonly property int formFactor: root.applet.formFactor

    Binding {
        target: root.applet
        property: "backgroundHints"
        value: root.config.showBackground
            ? PlasmaCore.Types.DefaultBackground : PlasmaCore.Types.NoBackground
    }

    // Number words are shared by hours and minute distances.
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

    function numberText(value) {
        const translate = root.numberWords[value];
        if (!translate)
            throw new RangeError("Invalid clock number");
        return translate();
    }

    function hourText(hour, use24Hour, exact) {
        if (hour === 0)
            return exact ? i18nc("clock exact midnight", "Midnight")
                         : i18nc("clock relative midnight", "Midnight");
        if (hour === 12)
            return exact ? i18nc("clock exact noon", "Noon")
                         : i18nc("clock relative noon", "Noon");
        const displayed = use24Hour ? hour : hour % 12;
        if (exact && displayed === 1)
            return i18nc("clock exact hour one", "One");
        return root.numberText(displayed);
    }

    function timeInWords(date, use24Hour) {
        const hour = date.getHours();
        const minute = date.getMinutes();
        if (minute === 0 && (hour === 0 || hour === 12))
            return root.hourText(hour, use24Hour, true);

        let template;
        if (minute === 0) {
            // i18n: {current} is the exact hour.
            template = i18nc("clock template exact hour", "{current} o'Clock");
        } else if (minute === 15) {
            // i18n: {current} and {next} are hour words; choose the appropriate hour.
            template = i18nc("clock template quarter after", "Quarter after {current}");
        } else if (minute === 30) {
            // i18n: {current} and {next} are hour words; choose the appropriate hour.
            template = i18nc("clock template half", "Half past {current}");
        } else if (minute === 45) {
            // i18n: {current} and {next} are hour words; choose the appropriate hour.
            template = i18nc("clock template quarter before", "Quarter 'til {next}");
        } else if (minute < 30) {
            // i18n: {number} is the minute distance; {current} and {next} are hour words.
            template = i18nc("clock template after", "{number} after {current}");
        } else {
            // i18n: {number} is the minute distance; {current} and {next} are hour words.
            template = i18nc("clock template before", "{number} 'til {next}");
        }
        return template.replace(/\{(number|current|next)\}/g, function(token, which) {
            if (which === "number")
                return root.numberText(minute < 30 ? minute : 60 - minute);
            const target = which === "current" ? hour : (hour + 1) % 24;
            return root.hourText(target, use24Hour, minute === 0 && which === "current");
        });
    }

    preferredRepresentation: fullRepresentation

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentTime = new Date()
    }

    fullRepresentation: Item {
        // Request room for the effect without consuming the label's content box
        // when a panel gives us less than the preferred size.
        readonly property bool hasShadow: root.config.shadowEnabled
        readonly property real shadowExtent: hasShadow
            ? Math.ceil(16 * root.config.shadowBlur / 100) : 0
        implicitWidth: clockLabel.implicitWidth + 2 * (shadowExtent
            + (hasShadow ? Math.abs(root.config.shadowOffsetX) : 0))
        implicitHeight: clockLabel.implicitHeight + 2 * (shadowExtent
            + (hasShadow ? Math.abs(root.config.shadowOffsetY) : 0))
        Layout.minimumWidth: root.formFactor === PlasmaCore.Types.Horizontal ? implicitWidth : 0
        Layout.minimumHeight: root.formFactor === PlasmaCore.Types.Vertical ? implicitHeight : 0
        Layout.preferredWidth: implicitWidth
        Layout.preferredHeight: implicitHeight

        PlasmaComponents.Label {
            id: clockLabel
            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width)
            height: Math.min(implicitHeight, parent.height)
            text: root.timeInWords(root.currentTime, root.config.use24Hour)
            textFormat: Text.PlainText
            color: root.config.useSystemTextColor
                ? Kirigami.Theme.textColor
                : root.config.textColor
            font: Qt.font({
                family: root.config.fontFamily || Kirigami.Theme.defaultFont.family,
                pointSize: root.config.fontSize > 0
                    ? root.config.fontSize : Kirigami.Theme.defaultFont.pointSize,
                weight: root.config.fontWeight > 0
                    ? root.config.fontWeight : Kirigami.Theme.defaultFont.weight,
                italic: root.config.fontItalic < 0
                    ? Kirigami.Theme.defaultFont.italic : root.config.fontItalic === 1,
                capitalization: Font.SmallCaps
            })
            layer.enabled: parent.hasShadow
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: root.config.shadowColor
                shadowHorizontalOffset: root.config.shadowOffsetX
                shadowVerticalOffset: root.config.shadowOffsetY
                shadowBlur: root.config.shadowBlur / 100
                blurMax: 16
                autoPaddingEnabled: true
                // Auto-padding covers blur; add room for displacement too.
                paddingRect: Qt.rect(Math.abs(shadowHorizontalOffset),
                    Math.abs(shadowVerticalOffset),
                    Math.abs(shadowHorizontalOffset),
                    Math.abs(shadowVerticalOffset))
            }
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

}
