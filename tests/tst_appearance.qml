import QtQuick
import QtTest
import org.kde.plasma.components as PlasmaComponents

TestCase {
    id: testCase
    name: "Appearance"

    function i18nc(context, text) { return text }

    Component {
        id: settingsComponent
        QtObject {
            property bool use24Hour: false
            property bool showBackground: true
            property bool shadowEnabled: false
            property int shadowBlur: 30
            property int shadowOffsetX: 2
            property int shadowOffsetY: 2
            property color shadowColor: "black"
            property bool useSystemTextColor: true
            property color textColor: "white"
            property string fontFamily: "DejaVu Sans"
            property int fontSize: 24
            property int fontWeight: Font.Normal
            property int fontItalic: 0
        }
    }

    Component {
        id: referenceLabel
        PlasmaComponents.Label {
            property string requestedFamily
            property int requestedWeight
            textFormat: Text.PlainText
            font: Qt.font({
                family: requestedFamily,
                pointSize: 24,
                weight: requestedWeight,
                italic: false,
                capitalization: Font.SmallCaps
            })
        }
    }

    function test_smallCapsFontUpdates() {
        const settings = createTemporaryObject(settingsComponent, testCase);
        const component = Qt.createComponent("../package/contents/ui/main.qml");
        compare(component.status, Component.Ready, component.errorString());
        const clock = createTemporaryObject(component, testCase, {
            config: settings,
            formFactor: 0
        });
        verify(clock !== null, component.errorString());
        clock.currentTime = new Date(2026, 0, 1, 8, 47);
        const representation = clock.fullRepresentation.createObject(testCase);
        verify(representation !== null);
        const label = representation.children[0];
        verify(label !== null);
        verify(label.implicitWidth > 0);

        for (const change of [
            { family: "DejaVu Sans", weight: Font.Bold },
            { family: "DejaVu Serif", weight: Font.Bold }
        ]) {
            settings.fontFamily = change.family;
            settings.fontWeight = change.weight;
            const reference = createTemporaryObject(referenceLabel, testCase, {
                text: label.text,
                requestedFamily: change.family,
                requestedWeight: change.weight
            });
            verify(reference !== null);
            tryVerify(() => Math.abs(label.implicitWidth - reference.implicitWidth) < 0.1);
        }
        representation.destroy();
    }
}
