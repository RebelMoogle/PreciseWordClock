import org.kde.plasma.configuration
import "../ui" as UI

ConfigModel {
    id: configModel
    readonly property UI.Strings strings: UI.Strings {}

    ConfigCategory {
        name: configModel.strings.appearance()
        icon: "preferences-desktop-font"
        source: "configAppearance.qml"
    }
}