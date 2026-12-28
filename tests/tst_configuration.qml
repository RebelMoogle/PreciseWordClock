import QtQuick
import QtQuick.Controls as QQC2
import QtTest

TestCase {
    id: testCase
    name: "Configuration"
    when: windowShown
    width: 800
    height: 800

    // Plasma normally supplies this context function.
    function i18n(text) { return text; }

    Component {
        id: hostComponent
        Item { width: 800; height: 800 }
    }

    function findReset(item) {
        if (item instanceof QQC2.ToolButton && item.text === "Use system default")
            return item;
        for (let child of item.children) {
            const found = findReset(child);
            if (found)
                return found;
        }
        return null;
    }

    function test_completeFontReset() {
        const host = createTemporaryObject(hostComponent, testCase);
        const component = Qt.createComponent("../package/contents/ui/configAppearance.qml");
        compare(component.status, Component.Ready, component.errorString());
        const page = component.createObject(host, {
            cfg_fontFamily: "Sans Serif", cfg_fontSize: 24,
            cfg_fontWeight: Font.Bold, cfg_fontItalic: 1
        });
        verify(page !== null, component.errorString());
        const reset = findReset(page);
        verify(reset !== null);
        verify(reset.enabled);
        reset.clicked();
        compare(page.cfg_fontFamily, "");
        compare(page.cfg_fontSize, 0);
        compare(page.cfg_fontWeight, 0);
        compare(page.cfg_fontItalic, -1);
        verify(!reset.enabled);
        page.cfg_fontItalic = 0;
        verify(reset.enabled, "Explicit upright must be resettable too");
        reset.clicked();
        page.cfg_fontSize = 18;
        verify(reset.enabled, "A size-only override must be resettable");
    }
}
