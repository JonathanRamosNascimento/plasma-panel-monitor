import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

// Rótulo e valor em cima, barra embaixo.
ColumnLayout {
    property string label
    property string valueText
    property var value: null
    property bool colorByLoad: true

    Layout.fillWidth: true
    spacing: 2

    RowLayout {
        Layout.fillWidth: true
        PC3.Label {
            Layout.fillWidth: true
            Layout.preferredWidth: 0
            text: label
            elide: Text.ElideMiddle
        }
        PC3.Label { text: valueText }
    }
    LevelBar {
        Layout.fillWidth: true
        value: parent.value
        colorByLoad: parent.colorByLoad
    }
}
