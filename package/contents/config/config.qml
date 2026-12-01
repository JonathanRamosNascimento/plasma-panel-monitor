import org.kde.plasma.configuration
import "../ui/i18n.js" as I18n

ConfigModel {
    ConfigCategory {
        name: I18n.tr("Panel")
        icon: "preferences-desktop-theme"
        source: "configGeneral.qml"
    }
}
