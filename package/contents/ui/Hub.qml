import QtQuick
import org.kde.ksysguard.sensors as Sensors
import "metrics.js" as Metrics

// Assina os sensores necessários e publica, a cada intervalo, uma foto dos
// valores (values) e o histórico recente (history).
Item {
    id: hub

    property var panelKeys: []
    property bool detailed: false // janela aberta: lê tudo
    property int interval: 2000
    readonly property int historyLength: 60

    readonly property alias devices: discovery.devices
    property var values: ({})
    property var history: ({})

    // As listas só trocam de valor quando o conteúdo muda; recriar os sensores
    // à toa faria os números piscarem.
    property var baseIds: []
    property var detailIds: []

    readonly property string wantedBase: JSON.stringify(Metrics.unique(
        Metrics.backgroundSensors().concat(Metrics.panelSensors(panelKeys, devices))))
    readonly property string wantedDetail: JSON.stringify(detailed
        ? Metrics.detailSensors(devices).filter(id => JSON.parse(wantedBase).indexOf(id) < 0) : [])

    onWantedBaseChanged: { baseIds = JSON.parse(wantedBase); soon.restart() }
    onWantedDetailChanged: { detailIds = JSON.parse(wantedDetail); soon.restart() }
    Component.onCompleted: {
        baseIds = JSON.parse(wantedBase)
        detailIds = JSON.parse(wantedDetail)
        soon.start()
    }

    function sample(record) {
        var next = {}
        var groups = [base, extra]
        for (var g = 0; g < groups.length; g++) {
            for (var i = 0; i < groups[g].count; i++) {
                var sensor = groups[g].objectAt(i)
                if (sensor && sensor.value !== undefined) next[sensor.sensorId] = sensor.value
            }
        }
        values = next
        if (!record) return

        // Sensor desligado perde o histórico, para o gráfico não emendar um buraco.
        var series = {}
        for (var id in next) {
            if (Metrics.keepsHistory(id))
                series[id] = (history[id] || []).concat(Number(next[id])).slice(-historyLength)
        }
        history = series
    }

    Discovery { id: discovery }

    Instantiator {
        id: base
        model: hub.baseIds
        delegate: Sensors.Sensor {
            required property string modelData
            sensorId: modelData
            updateRateLimit: hub.interval
        }
    }
    Instantiator {
        id: extra
        model: hub.detailIds
        delegate: Sensors.Sensor {
            required property string modelData
            sensorId: modelData
            updateRateLimit: hub.interval
        }
    }

    Timer { interval: hub.interval; running: true; repeat: true; onTriggered: hub.sample(true) }
    // Leitura extra logo depois de assinar, para não esperar um ciclo inteiro.
    Timer { id: soon; interval: 700; onTriggered: hub.sample(false) }
}
