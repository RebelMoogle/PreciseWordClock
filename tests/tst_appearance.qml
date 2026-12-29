import QtQuick
import QtTest
import "../package/contents/ui/Appearance.js" as Appearance
import org.kde.plasma.components as PlasmaComponents

TestCase {
    id: testCase
    name: "Appearance"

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

    function test_wordInitials_data() {
        return [
            { tag: "connecting words", input: "thirteen to nine", expected: "Thirteen to Nine" },
            { tag: "til connector", input: "thirteen 'til four", expected: "Thirteen 'til Four" },
            { tag: "quarter and named hour", input: "quarter 'til noon", expected: "Quarter 'til Noon" },
            { tag: "midnight", input: "quarter after midnight", expected: "Quarter after Midnight" },
            { tag: "half past", input: "Half past eight", expected: "Half past Eight" },
            { tag: "hyphen", input: "twenty-one after eight", expected: "Twenty-One after Eight" },
            { tag: "apostrophe", input: "eight o'clock", expected: "Eight o'Clock" },
            { tag: "curly apostrophe", input: "eight o’clock", expected: "Eight o’Clock" },
            { tag: "other connectors", input: "one before two of three", expected: "One before Two of Three" }
        ];
    }

    function test_wordInitials(data) {
        compare(Appearance.wordInitials(data.input), data.expected);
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
