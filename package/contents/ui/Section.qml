import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

// Bloco da janela: título, valor de destaque à direita e o conteúdo.
ColumnLayout {
    property string title
    property string detail
    property string headline

    Layout.fillWidth: true
    spacing: Kirigami.Units.smallSpacing

    RowLayout {
        Layout.fillWidth: true
        Kirigami.Heading { level: 3; text: title }
        PC3.Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: detail
            elide: Text.ElideRight
            opacity: 0.6
            font: Kirigami.Theme.smallFont
        }
        Kirigami.Heading { level: 3; text: headline }
    }
}
