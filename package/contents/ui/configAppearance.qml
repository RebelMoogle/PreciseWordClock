import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls

Kirigami.FormLayout {
    id: page

    property int cfg_fontWeight
    property int cfg_fontItalic
    property alias cfg_shadowOffsetX: shadowOffsetX.value
    property alias cfg_shadowOffsetY: shadowOffsetY.value
    property alias cfg_shadowBlur: shadowBlur.value
    property string cfg_fontFamily
    property alias cfg_fontSize: fontSize.value
    property alias cfg_use24Hour: use24Hour.checked
    property alias cfg_showBackground: showBackground.checked
    property alias cfg_useSystemTextColor: useSystemTextColor.checked
    property alias cfg_textColor: textColor.color
    property alias cfg_shadowEnabled: shadowEnabled.checked
    property alias cfg_shadowColor: shadowColor.color

    QQC2.CheckBox {
        id: use24Hour
        Kirigami.FormData.label: i18n("Time format:")
        text: i18n("Use 24-hour time")
    }

    QQC2.CheckBox {
        id: showBackground
        Kirigami.FormData.label: i18n("Background:")
        text: i18n("Show widget background")
    }

    RowLayout {
        Kirigami.FormData.label: i18n("Font:")

        QQC2.Button {
            text: page.cfg_fontFamily || i18n("System default")
            font.family: page.cfg_fontFamily || Kirigami.Theme.defaultFont.family
            font.weight: page.cfg_fontWeight > 0
                ? page.cfg_fontWeight : Kirigami.Theme.defaultFont.weight
            font.italic: page.cfg_fontItalic < 0
                ? Kirigami.Theme.defaultFont.italic : page.cfg_fontItalic === 1
            onClicked: {
                fontDialog.selectedFont = Qt.font({
                    family: page.cfg_fontFamily || Kirigami.Theme.defaultFont.family,
                    weight: page.cfg_fontWeight > 0
                        ? page.cfg_fontWeight : Kirigami.Theme.defaultFont.weight,
                    italic: page.cfg_fontItalic < 0
                        ? Kirigami.Theme.defaultFont.italic : page.cfg_fontItalic === 1,
                    pointSize: fontSize.value > 0
                        ? fontSize.value
                        : Kirigami.Theme.defaultFont.pointSize
                })
                fontDialog.open()
            }
        }

        QQC2.ToolButton {
            icon.name: "edit-clear"
            text: i18n("Use system default")
            display: QQC2.AbstractButton.IconOnly
            enabled: page.cfg_fontFamily !== "" || fontSize.value !== 0
                || page.cfg_fontWeight !== 0 || page.cfg_fontItalic !== -1
            onClicked: {
                page.cfg_fontFamily = ""
                fontSize.value = 0
                page.cfg_fontWeight = 0
                page.cfg_fontItalic = -1
            }

            QQC2.ToolTip.text: text
            QQC2.ToolTip.visible: hovered
        }
    }

    QQC2.SpinBox {
        id: fontSize
        Kirigami.FormData.label: i18n("Font size:")
        from: 0
        to: 200
        editable: true
        textFromValue: function(value, locale) {
            return value === 0 ? i18n("System default") : value.toLocaleString(locale)
        }
        valueFromText: function(text, locale) {
            return text === i18n("System default") ? 0 : Number.fromLocaleString(locale, text)
        }
    }

    QQC2.CheckBox {
        id: useSystemTextColor
        Kirigami.FormData.label: i18n("Text color:")
        text: i18n("Use system color")
    }

    KQuickControls.ColorButton {
        id: textColor
        Kirigami.FormData.label: i18n("Custom text color:")
        enabled: !useSystemTextColor.checked
        showAlphaChannel: true
    }

    QQC2.CheckBox {
        id: shadowEnabled
        Kirigami.FormData.label: i18n("Shadow:")
        text: i18n("Show text shadow")
    }

    KQuickControls.ColorButton {
        id: shadowColor
        Kirigami.FormData.label: i18n("Shadow color:")
        enabled: shadowEnabled.checked
        showAlphaChannel: true
    }

    QQC2.SpinBox {
        id: shadowOffsetX
        Kirigami.FormData.label: i18n("Shadow horizontal offset (px):")
        from: -32
        to: 32
        editable: true
        enabled: shadowEnabled.checked
    }

    QQC2.SpinBox {
        id: shadowOffsetY
        Kirigami.FormData.label: i18n("Shadow vertical offset (px):")
        from: -32
        to: 32
        editable: true
        enabled: shadowEnabled.checked
    }

    QQC2.Slider {
        id: shadowBlur
        Kirigami.FormData.label: i18n("Shadow softness:")
        from: 0
        to: 100
        stepSize: 1
        snapMode: QQC2.Slider.SnapAlways
        enabled: shadowEnabled.checked
        QQC2.ToolTip.text: i18n("%1%", Math.round(value))
        QQC2.ToolTip.visible: hovered || pressed
    }

    FontDialog {
        id: fontDialog
        title: i18n("Choose a font")
        onAccepted: {
            page.cfg_fontWeight = selectedFont.weight
            page.cfg_fontItalic = selectedFont.italic ? 1 : 0
            page.cfg_fontFamily = selectedFont.family
            fontSize.value = selectedFont.pointSize
        }
    }
}