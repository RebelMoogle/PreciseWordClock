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

    readonly property ClockFormatter formatter: ClockFormatter {}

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
            text: root.formatter.timeInWords(root.currentTime, root.config.use24Hour)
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
