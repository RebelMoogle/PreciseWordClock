import QtQuick
import QtQuick.Layouts
import QtTest
import org.kde.plasma.core as PlasmaCore

TestCase {
    id: testCase
    name: "ClockLayout"
    when: windowShown

    function i18nc(context, text) { return text }

    Component {
        id: appletComponent
        QtObject {
            property int backgroundHints: -1
        }
    }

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

    function test_timeInWords_data() {
        return [
            { tag: "midnight 12", hour: 0, minute: 0, use24Hour: false, expected: "Midnight" },
            { tag: "midnight 24", hour: 0, minute: 0, use24Hour: true, expected: "Midnight" },
            { tag: "noon 12", hour: 12, minute: 0, use24Hour: false, expected: "Noon" },
            { tag: "noon 24", hour: 12, minute: 0, use24Hour: true, expected: "Noon" },
            { tag: "hour 12", hour: 13, minute: 0, use24Hour: false, expected: "One o'Clock" },
            { tag: "hour 24", hour: 13, minute: 0, use24Hour: true, expected: "Thirteen o'Clock" },
            { tag: "quarter after 12", hour: 15, minute: 15, use24Hour: false, expected: "Quarter after Three" },
            { tag: "quarter after 24", hour: 15, minute: 15, use24Hour: true, expected: "Quarter after Fifteen" },
            { tag: "quarter til 12", hour: 15, minute: 45, use24Hour: false, expected: "Quarter 'til Four" },
            { tag: "quarter til 24", hour: 15, minute: 45, use24Hour: true, expected: "Quarter 'til Sixteen" },
            { tag: "thirteen til 12", hour: 15, minute: 47, use24Hour: false, expected: "Thirteen 'til Four" },
            { tag: "thirteen til 24", hour: 15, minute: 47, use24Hour: true, expected: "Thirteen 'til Sixteen" },
            { tag: "two after", hour: 4, minute: 2, use24Hour: false, expected: "Two after Four" },
            { tag: "twenty-two after", hour: 8, minute: 22, use24Hour: false, expected: "Twenty-Two after Eight" },
            { tag: "twenty-two before", hour: 8, minute: 38, use24Hour: false, expected: "Twenty-Two 'til Nine" },
            { tag: "half past ordinary", hour: 8, minute: 30, use24Hour: false, expected: "Half past Eight" },
            { tag: "half past eleven 12", hour: 23, minute: 30, use24Hour: false, expected: "Half past Eleven" },
            { tag: "half past twenty-three 24", hour: 23, minute: 30, use24Hour: true, expected: "Half past Twenty-Three" },
            { tag: "after midnight rollover 12", hour: 0, minute: 31, use24Hour: false, expected: "Twenty-Nine 'til One" },
            { tag: "quarter til noon", hour: 11, minute: 45, use24Hour: false, expected: "Quarter 'til Noon" },
            { tag: "quarter til noon 24", hour: 11, minute: 45, use24Hour: true, expected: "Quarter 'til Noon" },
            { tag: "quarter after noon", hour: 12, minute: 15, use24Hour: true, expected: "Quarter after Noon" },
            { tag: "half past noon", hour: 12, minute: 30, use24Hour: false, expected: "Half past Noon" },
            { tag: "noon rollover", hour: 11, minute: 31, use24Hour: true, expected: "Twenty-Nine 'til Noon" },
            { tag: "quarter til midnight", hour: 23, minute: 45, use24Hour: false, expected: "Quarter 'til Midnight" },
            { tag: "quarter til midnight 24", hour: 23, minute: 45, use24Hour: true, expected: "Quarter 'til Midnight" },
            { tag: "quarter after midnight", hour: 0, minute: 15, use24Hour: false, expected: "Quarter after Midnight" },
            { tag: "half past midnight", hour: 0, minute: 30, use24Hour: true, expected: "Half past Midnight" },
            { tag: "midnight rollover", hour: 23, minute: 31, use24Hour: false, expected: "Twenty-Nine 'til Midnight" },
            { tag: "last minute 12", hour: 23, minute: 59, use24Hour: false, expected: "One 'til Midnight" },
            { tag: "last minute 24", hour: 23, minute: 59, use24Hour: true, expected: "One 'til Midnight" }
        ]
    }

    function test_timeInWords(data) {
        const fixture = createClock(PlasmaCore.Types.Horizontal)
        const date = new Date(2026, 0, 1, data.hour, data.minute)
        compare(fixture.clock.formatter.timeInWords(date, data.use24Hour), data.expected)
    }

    function test_allMinutesHaveCompleteText() {
        const fixture = createClock(PlasmaCore.Types.Horizontal)
        for (const use24Hour of [false, true]) {
            for (let hour = 0; hour < 24; ++hour) {
                for (let minute = 0; minute < 60; ++minute) {
                    const text = fixture.clock.formatter.timeInWords(new Date(2026, 0, 1, hour, minute), use24Hour)
                    verify(text.length > 0, `${hour}:${minute}`)
                    verify(!/[{}]/.test(text), `${hour}:${minute}: ${text}`)
                }
            }
        }
    }

    function test_liveTimeFormatChange() {
        const fixture = createClock(PlasmaCore.Types.Horizontal)
        const label = fixture.representation.children[0]
        fixture.clock.currentTime = new Date(2026, 0, 1, 13, 0)
        tryCompare(label, "text", "One o'Clock")
        fixture.settings.use24Hour = true
        tryCompare(label, "text", "Thirteen o'Clock")
        fixture.settings.use24Hour = false
        tryCompare(label, "text", "One o'Clock")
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
