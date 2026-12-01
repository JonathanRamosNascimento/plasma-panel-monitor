import QtQuick
import org.kde.ksysguard.sensors as Sensors
import "metrics.js" as Metrics

// Descobre GPUs, discos, interfaces etc. percorrendo a árvore de sensores.
// Não assina nenhum sensor, então não acorda hardware.
QtObject {
    id: discovery

    property var devices: Metrics.classify([])

    function walk(parent, group, out) {
        for (var row = 0; row < tree.rowCount(parent); row++) {
            var index = tree.index(row, 0, parent)
            var id = tree.data(index, Sensors.SensorTreeModel.SensorId)
            if (id) out.push({ id: id, group: group })
            walk(index, tree.data(index, Qt.DisplayRole), out)
        }
        return out
    }

    function scan() {
        var next = Metrics.classify(walk(tree.index(-1, -1), "", []))
        if (JSON.stringify(next) !== JSON.stringify(devices)) devices = next
    }

    property var tree: Sensors.SensorTreeModel { id: tree }

    // A árvore chega aos poucos e muda quando um dispositivo entra ou sai.
    property Timer debounce: Timer { id: debounce; interval: 300; onTriggered: discovery.scan() }
    property Connections watcher: Connections {
        target: tree
        function onRowsInserted() { debounce.restart() }
        function onRowsRemoved() { debounce.restart() }
        function onModelReset() { debounce.restart() }
    }
    Component.onCompleted: debounce.start()
}
