import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

// Linha de informações curtas: "Temperatura 51°C · Frequência 4,5 GHz".
// Pares sem dado ("—") ficam de fora.
PC3.Label {
    property var pairs: []

    Layout.fillWidth: true
    wrapMode: Text.WordWrap
    font: Kirigami.Theme.smallFont
    opacity: 0.75
    visible: text !== ""
    text: pairs.filter(p => p[1] !== "—").map(p => p[0] + " " + p[1]).join("  ·  ")
}
