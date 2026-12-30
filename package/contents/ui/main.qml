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

    readonly property Strings strings: Strings {}

    function numberText(value) {
        return root.strings.number(value);
    }

    function hourText(hour, use24Hour, exact) {
        if (hour === 0)
            return exact ? root.strings.exactMidnight() : root.strings.relativeMidnight();
        if (hour === 12)
            return exact ? root.strings.exactNoon() : root.strings.relativeNoon();
        const displayed = use24Hour ? hour : hour % 12;
        const word = exact && displayed === 1
            ? root.strings.exactOne() : root.numberText(displayed);
        const template = displayed === 1 ? root.strings.singularHour() : root.strings.pluralHour();
        return template.replace("{number}", word);
    }

    function timeInWords(date, use24Hour) {
        const hour = date.getHours();
        const minute = date.getMinutes();
        if (minute === 0 && (hour === 0 || hour === 12))
            return root.hourText(hour, use24Hour, true);

        let template;
        if (minute === 0) {
            template = root.strings.exactHour();
        } else if (minute === 15) {
            template = root.strings.quarterAfter();
        } else if (minute === 30) {
            template = hour === 0 || hour === 12
                ? root.strings.halfNoonMidnight() : root.strings.half();
        } else if (minute === 45) {
            template = root.strings.quarterBefore();
        } else if (minute < 30) {
            template = root.strings.after();
        } else {
            template = root.strings.before();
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
