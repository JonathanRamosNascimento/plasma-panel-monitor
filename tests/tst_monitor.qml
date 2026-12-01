// QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_monitor.qml
// Os testes "live" leem os sensores reais desta máquina.
import QtQuick
import QtTest
import "../package/contents/ui"
import "../package/contents/ui/metrics.js" as Metrics

TestCase {
    id: testCase
    name: "PanelMonitor"
    when: windowShown
    visible: true
    width: 700
    height: 1000

    readonly property var machine: Metrics.classify([
        { id: "cpu/cpu1/usage", group: "x" }, { id: "cpu/cpu0/usage", group: "x" },
        { id: "gpu/gpu1/usage", group: "TU117 [GeForce RTX 3050]" },
        { id: "gpu/gpu0/usage", group: "Alder Lake [Intel Graphics]" },
        { id: "gpu/all/usage", group: "all" }, { id: "gpu/gpu\\d+/usage", group: "modelo" },
        { id: "disk/abc/used", group: "d" }, { id: "disk/all/used", group: "d" },
        { id: "disk/(?!all).*/used", group: "modelo" },
        { id: "network/wlan0/download", group: "n" }, { id: "network/all/download", group: "n" },
        { id: "lmsensors/chip/fan1", group: "f" }, { id: "lmsensors/nvme-pci-1/temp1", group: "f" }])

    function test_classify_ignores_aggregates_and_templates() {
        compare(machine.gpus.map(g => g.key), ["gpu0", "gpu1"])
        compare(machine.gpus.map(g => g.vendor), ["intel", "nvidia"])
        compare(machine.disks, ["abc"])
        compare(machine.interfaces, ["wlan0"])
        compare(machine.cores, [0, 1])
        compare(machine.fans.length, 1)
        compare(machine.diskTemps.length, 1)
    }

    function test_options_skip_what_integrated_intel_does_not_report() {
        var keys = Metrics.options(machine).map(o => o.key)
        verify(keys.indexOf("gpu0") >= 0)
        verify(keys.indexOf("gpu0.temp") < 0)
        verify(keys.indexOf("gpu1.temp") >= 0)
        verify(keys.indexOf("gpu1.vram") >= 0)
    }

    function test_same_vendor_gets_numbered() {
        var gpus = [{ key: "gpu0", vendor: "nvidia" }, { key: "gpu1", vendor: "nvidia" }]
        compare(gpus.map(g => Metrics.gpuTag(g, gpus)), ["NV1", "NV2"])
    }

    function test_panel_model_follows_order_and_skips_unknown() {
        var model = Metrics.panelModel(["net", "gpu9", "cpu"], machine,
            { "cpu/all/usage": 42.4, "network/all/download": 1248, "network/all/upload": 606 }, {})
        compare(model.map(i => i.key), ["net", "cpu"])
        compare(model[0].kind, "rate")
        compare(model[0].lines[1].text, "606B")
        compare(model[1].text, "42%")
        fuzzyCompare(model[1].fraction, 0.424, 0.001)
    }

    function test_missing_values_show_a_dash() {
        var model = Metrics.panelModel(["cpu", "gpu1.vram", "gpu1.temp"], machine,
            { "gpu/gpu1/temperature": 0, "gpu/gpu1/usedVram": 5, "gpu/gpu1/totalVram": 0 }, {})
        compare(model.map(i => i.text), ["—", "—", "—"])
        compare(model.map(i => i.fraction), [null, null, null])
    }

    function test_formats() {
        var dot = Qt.locale().decimalPoint
        compare(Metrics.bytes(0), "0B")
        compare(Metrics.bytes(999), "999B")
        compare(Metrics.bytes(1000), "1" + dot + "0K")
        compare(Metrics.bytes(12 * 1024), "12K")
        compare(Metrics.bytes(1.5 * 1048576), "1" + dot + "5M")
        compare(Metrics.size(8 * 1073741824), "8" + dot + "0 GiB")
        compare(Metrics.uptime(90061), "1d 1h 1min")
        compare(Metrics.uptime(59), "0min")
    }

    function test_gpu_is_not_read_in_the_background() {
        verify(!Metrics.backgroundSensors().some(id => id.indexOf("gpu/") === 0))
        compare(Metrics.panelSensors(["cpu", "ram"], machine).filter(id => id.indexOf("gpu/") === 0), [])
        verify(Metrics.panelSensors(["gpu1"], machine).indexOf("gpu/gpu1/usage") >= 0)
    }

    function test_every_style_draws_every_item() {
        var keys = Metrics.options(machine).map(o => o.key)
        var example = Metrics.sample(keys, machine)
        var component = Qt.createComponent("../package/contents/ui/CompactView.qml")
        compare(component.status, Component.Ready, component.errorString())
        Metrics.STYLES.forEach(style => {
            var view = createTemporaryObject(component, testCase, {
                height: 36, style: style.key,
                items: Metrics.panelModel(keys, machine, example.values, example.history) })
            waitForRendering(view)
            verify(view.implicitWidth > keys.length * 15, style.key + " " + view.implicitWidth)
        })
    }

    function configPage(items) {
        var component = Qt.createComponent("../package/contents/ui/configGeneral.qml")
        compare(component.status, Component.Ready, component.errorString())
        var page = createTemporaryObject(component, testCase,
            { cfg_panelItems: items, cfg_style: "bars", width: 700, height: 1000 })
        page.devices = machine
        waitForRendering(page)
        return page
    }

    function test_config_check_uncheck_and_reorder() {
        var page = configPage("ram,cpu")
        compare(page.cfg_panelItems, "ram,cpu") // abrir não altera nada
        compare(page.model.get(0).key, "ram")
        compare(page.model.get(1).key, "cpu")

        var net = findChild(page, "item_net")
        verify(net)
        page.setSelected(net.index, true)
        compare(page.cfg_panelItems, "ram,cpu,net")
        page.moveRow(1, -1)
        compare(page.cfg_panelItems, "cpu,ram,net")
        page.setSelected(0, false)
        compare(page.cfg_panelItems, "ram,net")
    }

    function test_config_keeps_items_of_absent_device() {
        var page = configPage("cpu,gpu7")
        page.setSelected(page.model.count - 1, true)
        compare(page.cfg_panelItems, "cpu,net,gpu7")
    }

    function test_config_style_radio() {
        var page = configPage("cpu")
        var rings = findChild(page, "style_rings")
        verify(rings)
        rings.clicked()
        compare(page.cfg_style, "rings")
    }

    function test_live_hub_reads_this_machine() {
        var hub = createTemporaryObject(hubComponent, testCase, { panelKeys: ["cpu", "ram"], interval: 500 })
        tryVerify(() => hub.devices.cores.length > 0, 5000)
        tryVerify(() => hub.values["cpu/all/usage"] !== undefined, 5000)
        tryVerify(() => hub.values["memory/physical/usedPercent"] > 0, 5000)
        verify(!hub.baseIds.some(id => id.indexOf("gpu/") === 0))
        compare(hub.detailIds, [])
        tryVerify(() => (hub.history["cpu/all/usage"] || []).length >= 2, 5000)

        hub.detailed = true
        tryVerify(() => hub.values["memory/physical/total"] > 0, 5000)
        tryVerify(() => hub.values["os/system/uptime"] > 0, 5000)
        hub.detailed = false
        compare(hub.detailIds, [])
    }

    Component { id: hubComponent; Hub {} }
}
