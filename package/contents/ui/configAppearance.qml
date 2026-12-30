import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kquickcontrols as KQuickControls

Kirigami.FormLayout {
    id: page
    readonly property Strings strings: Strings {}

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
        Kirigami.FormData.label: page.strings.timeFormatLabel()
        text: page.strings.use24Hour()
    }

    QQC2.CheckBox {
        id: showBackground
        Kirigami.FormData.label: page.strings.backgroundLabel()
        text: page.strings.showBackground()
    }

    RowLayout {
        Kirigami.FormData.label: page.strings.fontLabel()

        QQC2.Button {
            text: page.cfg_fontFamily || page.strings.defaultFontFamily()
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
            text: page.strings.resetFont()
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
        Kirigami.FormData.label: page.strings.fontSizeLabel()
        from: 0
        to: 200
        editable: true
        textFromValue: function(value, locale) {
            return value === 0 ? page.strings.defaultFontSize() : value.toLocaleString(locale)
        }
        valueFromText: function(text, locale) {
            return text === page.strings.defaultFontSize() ? 0 : Number.fromLocaleString(locale, text)
        }
    }

    QQC2.CheckBox {
        id: useSystemTextColor
        Kirigami.FormData.label: page.strings.textColorLabel()
        text: page.strings.useSystemColor()
    }

    KQuickControls.ColorButton {
        id: textColor
        Kirigami.FormData.label: page.strings.customTextColorLabel()
        enabled: !useSystemTextColor.checked
        showAlphaChannel: true
    }

    QQC2.CheckBox {
        id: shadowEnabled
        Kirigami.FormData.label: page.strings.shadowLabel()
        text: page.strings.showShadow()
    }

    KQuickControls.ColorButton {
        id: shadowColor
        Kirigami.FormData.label: page.strings.shadowColorLabel()
        enabled: shadowEnabled.checked
        showAlphaChannel: true
    }

    QQC2.SpinBox {
        id: shadowOffsetX
        Kirigami.FormData.label: page.strings.shadowOffsetXLabel()
        from: -32
        to: 32
        editable: true
        enabled: shadowEnabled.checked
    }

    QQC2.SpinBox {
        id: shadowOffsetY
        Kirigami.FormData.label: page.strings.shadowOffsetYLabel()
        from: -32
        to: 32
        editable: true
        enabled: shadowEnabled.checked
    }

    QQC2.Slider {
        id: shadowBlur
        Kirigami.FormData.label: page.strings.shadowSoftnessLabel()
        from: 0
        to: 100
        stepSize: 1
        snapMode: QQC2.Slider.SnapAlways
        enabled: shadowEnabled.checked
        QQC2.ToolTip.text: page.strings.shadowPercentage(Math.round(value))
        QQC2.ToolTip.visible: hovered || pressed
    }

    FontDialog {
        id: fontDialog
        title: page.strings.chooseFont()
        onAccepted: {
            page.cfg_fontWeight = selectedFont.weight
            page.cfg_fontItalic = selectedFont.italic ? 1 : 0
            page.cfg_fontFamily = selectedFont.family
            fontSize.value = selectedFont.pointSize
        }
    }
}