pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import "Appearance.js" as Appearance
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property date currentTime: new Date()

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
        let inbetweenText = "after"
        let hour = date.getHours();
        let minute = date.getMinutes();

        if (minute == 0) {
            return `${integerToWords(hour)} o'clock`
        }

        if (minute == 30){
            return `Half past ${integerToWords(hour)}`
        }

        if (minute > 30) {
            minute = 60 - minute
            hour = (hour + 1) % 24
            inbetweenText = "to"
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
        readonly property bool hasShadow: root.Plasmoid.configuration.shadowEnabled
        readonly property real shadowExtent: hasShadow
            ? Math.ceil(16 * root.Plasmoid.configuration.shadowBlur / 100) : 0
        implicitWidth: clockLabel.implicitWidth + 2 * (shadowExtent
            + (hasShadow ? Math.abs(root.Plasmoid.configuration.shadowOffsetX) : 0))
        implicitHeight: clockLabel.implicitHeight + 2 * (shadowExtent
            + (hasShadow ? Math.abs(root.Plasmoid.configuration.shadowOffsetY) : 0))

        PlasmaComponents.Label {
            id: clockLabel
            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width)
            height: Math.min(implicitHeight, parent.height)
            text: Appearance.wordInitials(root.timeInWords(root.currentTime))
            textFormat: Text.PlainText
            font.capitalization: Font.SmallCaps
            color: root.Plasmoid.configuration.useSystemTextColor
                ? Kirigami.Theme.textColor
                : root.Plasmoid.configuration.textColor
            font.family: root.Plasmoid.configuration.fontFamily
                || Kirigami.Theme.defaultFont.family
            font.pointSize: root.Plasmoid.configuration.fontSize > 0
                ? root.Plasmoid.configuration.fontSize
                : Kirigami.Theme.defaultFont.pointSize
            font.weight: root.Plasmoid.configuration.fontWeight > 0
                ? root.Plasmoid.configuration.fontWeight
                : Kirigami.Theme.defaultFont.weight
            font.italic: root.Plasmoid.configuration.fontItalic < 0
                ? Kirigami.Theme.defaultFont.italic
                : root.Plasmoid.configuration.fontItalic === 1
            layer.enabled: parent.hasShadow
            layer.effect: MultiEffect {
                shadowEnabled: true
                shadowColor: root.Plasmoid.configuration.shadowColor
                shadowHorizontalOffset: root.Plasmoid.configuration.shadowOffsetX
                shadowVerticalOffset: root.Plasmoid.configuration.shadowOffsetY
                shadowBlur: root.Plasmoid.configuration.shadowBlur / 100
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
