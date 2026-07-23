import QtQuick
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property date currentTime: new Date()

    function timeInWords(date) {
        const hour = date.getHours();
        const minute = date.getMinutes();
        // Replace with custom formatter
        return `${hour}:${minute.toString().padStart(2, "0")}`;
    }

    preferredRepresentation: compactRepresentation

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.currentTime = new Date()
    }

    fullRepresentation: PlasmaComponents.Label {
        text: root.timeInWords(root.currentTime)
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

}
