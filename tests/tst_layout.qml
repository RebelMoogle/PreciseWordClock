import QtQuick
import QtQuick.Layouts
import QtTest
import org.kde.plasma.core as PlasmaCore

TestCase {
    id: testCase
    name: "ClockLayout"
    when: windowShown

    Component {
        id: appletComponent
        QtObject {
            property int backgroundHints: -1
        }
    }

    Component {
        id: settingsComponent
        QtObject {
            property bool showBackground: true
            property bool shadowEnabled: false
            property int shadowBlur: 30
            property int shadowOffsetX: 2
            property int shadowOffsetY: 2
            property color shadowColor: "black"
            property bool useSystemTextColor: true
            property color textColor: "white"
            property string fontFamily: ""
            property int fontSize: 0
            property int fontWeight: 0
            property int fontItalic: -1
        }
    }

    Component {
        id: panelComponent
        RowLayout {
            width: 2000
            height: 100
            spacing: 0

            Rectangle {
                objectName: "neighbor"
                Layout.minimumWidth: 48
                Layout.preferredWidth: 48
                Layout.maximumWidth: 48
            }
        }
    }

    function createClock(formFactor) {
        const applet = createTemporaryObject(appletComponent, testCase)
        const settings = createTemporaryObject(settingsComponent, testCase)
        const panel = createTemporaryObject(panelComponent, testCase)
        const component = Qt.createComponent("../package/contents/ui/main.qml")
        compare(component.status, Component.Ready, component.errorString())
        const clock = createTemporaryObject(component, testCase, {
            applet: applet,
            config: settings,
            formFactor: formFactor,
            currentTime: new Date(2026, 0, 1, 1, 0)
        })
        verify(clock !== null, component.errorString())
        const representation = clock.fullRepresentation.createObject(panel)
        verify(representation !== null)
        return { clock: clock, panel: panel, representation: representation, settings: settings, applet: applet }
    }

    function test_backgroundFollowsSetting() {
        const fixture = createClock(PlasmaCore.Types.Horizontal)
        compare(fixture.applet.backgroundHints, PlasmaCore.Types.DefaultBackground)
        fixture.settings.showBackground = false
        tryCompare(fixture.applet, "backgroundHints", PlasmaCore.Types.NoBackground)
        fixture.settings.showBackground = true
        tryCompare(fixture.applet, "backgroundHints", PlasmaCore.Types.DefaultBackground)
    }

    function test_horizontalPanelTracksContent() {
        const fixture = createClock(PlasmaCore.Types.Horizontal)
        const representation = fixture.representation
        verify(representation.implicitWidth > 0)
        compare(representation.Layout.minimumWidth, representation.implicitWidth)
        compare(representation.Layout.minimumHeight, 0)
        compare(representation.Layout.preferredWidth, representation.implicitWidth)
        compare(representation.Layout.preferredHeight, representation.implicitHeight)

        const initialWidth = representation.implicitWidth
        fixture.clock.currentTime = new Date(2026, 0, 1, 11, 27)
        tryVerify(() => representation.implicitWidth > initialWidth)
        compare(representation.Layout.minimumWidth, representation.implicitWidth)
        compare(representation.Layout.preferredWidth, representation.implicitWidth)

        const textWidth = representation.implicitWidth
        fixture.settings.shadowEnabled = true
        tryCompare(representation, "implicitWidth", textWidth + 2 * (5 + 2))
        compare(representation.Layout.minimumWidth, representation.implicitWidth)
        const neighbor = findChild(fixture.panel, "neighbor")
        verify(neighbor !== null)
        tryVerify(() => representation.x >= neighbor.x + neighbor.width)
        tryVerify(() => representation.width >= representation.implicitWidth - 1)
    }

    function test_verticalPanelUsesHeight() {
        const fixture = createClock(PlasmaCore.Types.Vertical)
        const representation = fixture.representation
        compare(representation.Layout.minimumWidth, 0)
        compare(representation.Layout.minimumHeight, representation.implicitHeight)
        compare(representation.Layout.preferredWidth, representation.implicitWidth)
        compare(representation.Layout.preferredHeight, representation.implicitHeight)
    }
}
