pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import "Appearance.js" as Appearance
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

    function integerToWords(value) {
        const underTwenty = [
            "zero", "one", "two", "three", "four",
            "five", "six", "seven", "eight", "nine",
            "ten", "eleven", "twelve", "thirteen", "fourteen",
            "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"
        ];
        const tens = [
            "", "", "twenty", "thirty", "forty",
            "fifty", "sixty"
        ];

        if (!Number.isInteger(value) || value < 0 || value > 60)
            throw new RangeError("Expected an integer from 0 through 60");

        if (value < 20)
            return underTwenty[value];

        const remainder = value % 10;
        const result = tens[Math.floor(value / 10)];

        return remainder === 0
            ? result
            : `${result}-${underTwenty[remainder]}`;
    }


    function timeInWords(date) {
        let inbetweenText = "after";
        let hour = date.getHours();
        let minute = date.getMinutes();

        if (minute === 0) {
            return `${integerToWords(hour)} o'clock`;
        }

        if (minute === 30) {
            return `Half past ${integerToWords(hour)}`;
        }

        if (minute > 30) {
            minute = 60 - minute;
            hour = (hour + 1) % 24;
            inbetweenText = "to";
        }

        return `${integerToWords(minute)} ${inbetweenText} ${integerToWords(hour)}`;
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
            text: Appearance.wordInitials(root.timeInWords(root.currentTime))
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
