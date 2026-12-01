.pragma library
.import "i18n.js" as I18n

// Regras do monitor, sem dependência de sensores reais: o que existe na máquina,
// quais sensores cada item precisa e como formatar os valores.

var STYLES = [
    { key: "bars", title: I18n.tr("Bars") },
    { key: "text", title: I18n.tr("Text only") },
    { key: "columns", title: I18n.tr("Columns") },
    { key: "rings", title: I18n.tr("Rings") },
    { key: "graph", title: I18n.tr("Graph") }
]

// ---- descoberta ----

function vendorOf(name) {
    var text = String(name || "")
    if (/nvidia|geforce|quadro|\brtx\b|\bgtx\b/i.test(text)) return "nvidia"
    if (/intel/i.test(text)) return "intel"
    if (/\bamd\b|radeon|navi/i.test(text)) return "amd"
    return "other"
}

// entries: [{ id, group }] lidos da árvore de sensores; group é o nome do pai.
function classify(entries) {
    var devices = { gpus: [], disks: [], interfaces: [], cores: [], fans: [], diskTemps: [] }
    entries.forEach(function (entry) {
        var id = entry.id
        if (/[(\\*]/.test(id)) return // modelos genéricos, não sensores de verdade
        var m
        if ((m = id.match(/^gpu\/(gpu\d+)\/usage$/)))
            devices.gpus.push({ key: m[1], name: entry.group || m[1], vendor: vendorOf(entry.group) })
        else if ((m = id.match(/^disk\/([^\/]+)\/used$/))) {
            if (m[1] !== "all") devices.disks.push(m[1])
        } else if ((m = id.match(/^network\/([^\/]+)\/download$/))) {
            if (m[1] !== "all") devices.interfaces.push(m[1])
        } else if ((m = id.match(/^cpu\/cpu(\d+)\/usage$/)))
            devices.cores.push(Number(m[1]))
        else if (/^lmsensors\/[^\/]+\/fan\d+$/.test(id))
            devices.fans.push(id)
        else if (/^lmsensors\/nvme[^\/]*\/temp1$/.test(id))
            devices.diskTemps.push(id)
    })
    devices.gpus.sort(function (a, b) { return a.key.localeCompare(b.key, undefined, { numeric: true }) })
    devices.cores.sort(function (a, b) { return a - b })
    return devices
}

// Sigla curta da placa; numera quando há duas do mesmo fabricante.
function gpuTag(gpu, gpus) {
    var base = { nvidia: "NV", intel: "iGPU", amd: "AMD", other: "GPU" }[gpu.vendor]
    var same = gpus.filter(function (g) { return g.vendor === gpu.vendor })
    return same.length > 1 ? base + (same.findIndex(function (g) { return g.key === gpu.key }) + 1) : base
}

function gpuHeading(gpu) {
    return "GPU " + ({ nvidia: "NVIDIA", intel: "Intel", amd: "AMD", other: "" }[gpu.vendor])
}

function gpuModel(gpu) {
    var m = String(gpu.name).match(/\[(.+)\]/)
    return m ? m[1] : gpu.name
}

// ---- itens que podem ir para a barra ----

function options(devices) {
    var list = [
        { key: "cpu", title: I18n.tr("%1: usage", "CPU"), short: "CPU" },
        { key: "cputemp", title: I18n.tr("%1: temperature", "CPU"), short: "CPU°" },
        { key: "ram", title: I18n.tr("RAM memory"), short: "RAM" },
        { key: "swap", title: "Swap", short: "SWAP" }
    ]
    devices.gpus.forEach(function (gpu) {
        var tag = gpuTag(gpu, devices.gpus)
        var model = gpuModel(gpu)
        list.push({ key: gpu.key, title: I18n.tr("%1: usage", model), short: tag })
        // Vídeo integrado Intel não informa memória própria nem temperatura.
        if (gpu.vendor !== "intel") {
            list.push({ key: gpu.key + ".vram", title: I18n.tr("%1: video memory", model), short: "VRAM" })
            list.push({ key: gpu.key + ".temp", title: I18n.tr("%1: temperature", model), short: tag + "°" })
        }
    })
    list.push({ key: "disk", title: I18n.tr("Disk: used space"), short: I18n.tr("DISK") })
    list.push({ key: "diskio", title: I18n.tr("Disk: read and write"), short: "I/O" })
    list.push({ key: "net", title: I18n.tr("Network: download and upload"), short: I18n.tr("NET") })
    return list
}

function sensorsFor(key) {
    var m
    switch (key) {
    case "cpu": return ["cpu/all/usage"]
    case "cputemp": return ["cpu/all/averageTemperature"]
    case "ram": return ["memory/physical/usedPercent"]
    case "swap": return ["memory/swap/usedPercent"]
    case "disk": return ["disk/all/usedPercent"]
    case "diskio": return ["disk/all/read", "disk/all/write"]
    case "net": return ["network/all/download", "network/all/upload"]
    }
    if ((m = key.match(/^(gpu\d+)$/))) return ["gpu/" + m[1] + "/usage"]
    if ((m = key.match(/^(gpu\d+)\.vram$/))) return ["gpu/" + m[1] + "/usedVram", "gpu/" + m[1] + "/totalVram"]
    if ((m = key.match(/^(gpu\d+)\.temp$/))) return ["gpu/" + m[1] + "/temperature"]
    return []
}

function unique(list) {
    return list.filter(function (item, i) { return list.indexOf(item) === i })
}

function knownKeys(keys, devices) {
    var known = options(devices).map(function (o) { return o.key })
    return keys.filter(function (key) { return known.indexOf(key) >= 0 })
}

function panelSensors(keys, devices) {
    return unique([].concat.apply([], knownKeys(keys, devices).map(sensorsFor)))
}

// Baratos de ler: ficam sempre ligados, para o gráfico da janela já abrir cheio.
// GPU fica de fora para a placa dedicada poder dormir.
function backgroundSensors() {
    return ["cpu/all/usage", "memory/physical/usedPercent", "network/all/download",
            "network/all/upload", "disk/all/read", "disk/all/write"]
}

function detailSensors(devices) {
    var ids = backgroundSensors().concat([
        "cpu/all/averageTemperature", "cpu/all/maximumTemperature", "cpu/all/averageFrequency",
        "cpu/all/maximumFrequency", "cpu/loadaverages/loadaverage1", "cpu/loadaverages/loadaverage5",
        "cpu/loadaverages/loadaverage15", "memory/physical/used", "memory/physical/total",
        "memory/physical/application", "memory/physical/cache", "memory/physical/buffer",
        "memory/swap/used", "memory/swap/total", "memory/swap/usedPercent",
        "network/all/totalDownload", "network/all/totalUpload", "disk/all/used", "disk/all/total",
        "disk/all/usedPercent", "os/system/uptime"])
    devices.cores.forEach(function (n) { ids.push("cpu/cpu" + n + "/usage") })
    devices.gpus.forEach(function (gpu) {
        ["usage", "video", "usedVram", "totalVram", "temperature", "power", "coreFrequency"]
            .forEach(function (name) { ids.push("gpu/" + gpu.key + "/" + name) })
    })
    devices.disks.forEach(function (disk) {
        ["name", "used", "total"].forEach(function (name) { ids.push("disk/" + disk + "/" + name) })
    })
    devices.interfaces.forEach(function (net) {
        ["download", "upload", "signal", "ipv4address"]
            .forEach(function (name) { ids.push("network/" + net + "/" + name) })
    })
    return unique(ids.concat(devices.fans, devices.diskTemps))
}

function keepsHistory(id) {
    return !/^cpu\/cpu\d+\//.test(id)
        && /(usage|usedPercent|usedVram|temperature|averageTemperature|download|upload|read|write)$/.test(id)
}

// ---- formatação ----

function number(value, digits) {
    return value.toFixed(digits).replace(".", Qt.locale().decimalPoint)
}

function has(value) {
    return typeof value === "number" && isFinite(value)
}

function percent(value) {
    return has(value) ? Math.round(value) + "%" : "—"
}

// Zero em temperatura significa "o hardware não informa".
function temperature(value) {
    return has(value) && value > 0 ? Math.round(value) + "°C" : "—"
}

// 606B, 1,2K, 12K, 1,1M
function bytes(value) {
    if (!has(value)) return "—"
    var units = ["B", "K", "M", "G", "T"]
    var i = 0
    while (value >= 999.5 && i < units.length - 1) {
        value /= 1024
        i++
    }
    return number(value, i > 0 && value < 9.95 ? 1 : 0) + units[i]
}

function size(value) {
    if (!has(value)) return "—"
    var gib = value / 1073741824
    if (gib >= 1) return number(gib, gib < 100 ? 1 : 0) + " GiB"
    return Math.round(value / 1048576) + " MiB"
}

function speed(value) {
    return has(value) ? bytes(value) + "/s" : "—"
}

function frequency(megahertz) {
    if (!has(megahertz) || megahertz <= 0) return "—"
    return megahertz >= 1000 ? number(megahertz / 1000, 1) + " GHz" : Math.round(megahertz) + " MHz"
}

function uptime(seconds) {
    if (!has(seconds)) return "—"
    var days = Math.floor(seconds / 86400)
    var hours = Math.floor(seconds % 86400 / 3600)
    var minutes = Math.floor(seconds % 3600 / 60)
    return (days ? days + "d " : "") + (days || hours ? hours + "h " : "") + minutes + "min"
}

function clamp(value) {
    return Math.max(0, Math.min(1, value))
}

// Matiz (0 a 1): verde até 50%, amarelo em 70%, laranja em 85%, vermelho a partir de 95%.
function hue(fraction) {
    var stops = [[0.50, 130], [0.70, 52], [0.85, 28], [0.95, 0]]
    if (fraction <= stops[0][0]) return stops[0][1] / 360
    for (var i = 1; i < stops.length; i++) {
        var from = stops[i - 1], to = stops[i]
        if (fraction <= to[0])
            return (from[1] + (to[1] - from[1]) * (fraction - from[0]) / (to[0] - from[0])) / 360
    }
    return 0
}

// Escala comum para séries de taxa; o piso evita que ruído de poucos bytes encha o gráfico.
function normalizeRates(series) {
    var peak = 102400
    series.forEach(function (s) { s.forEach(function (v) { peak = Math.max(peak, v) }) })
    return series.map(function (s) { return s.map(function (v) { return v / peak }) })
}

// ---- modelo de desenho da barra ----

function panelItem(option, values, history) {
    var ids = sensorsFor(option.key)
    var item = { key: option.key, label: option.short, kind: "level", fraction: null,
                 text: "—", series: [], lines: [] }
    var scale = function (list, total) {
        return (list || []).map(function (v) { return clamp(v / total) })
    }

    if (option.key === "net" || option.key === "diskio") {
        var symbols = option.key === "net" ? ["↓", "↑"] : [I18n.tr("R"), I18n.tr("W")]
        item.kind = "rate"
        item.lines = ids.map(function (id, i) { return { symbol: symbols[i], text: bytes(values[id]) } })
        item.series = normalizeRates(ids.map(function (id) { return history[id] || [] }))
        return item
    }

    var value = values[ids[0]]
    if (/\.vram$/.test(option.key)) {
        var total = values[ids[1]]
        if (has(value) && has(total) && total > 0) {
            item.fraction = clamp(value / total)
            item.text = percent(item.fraction * 100)
            item.series = [scale(history[ids[0]], total)]
        }
        return item
    }

    var isTemperature = option.key === "cputemp" || /\.temp$/.test(option.key)
    if (has(value) && (!isTemperature || value > 0)) {
        item.fraction = clamp(value / 100)
        item.text = isTemperature ? Math.round(value) + "°" : percent(value)
    }
    item.series = [scale(history[ids[0]], 100)]
    return item
}

function panelModel(keys, devices, values, history) {
    var all = options(devices)
    return knownKeys(keys, devices).map(function (key) {
        return panelItem(all.find(function (o) { return o.key === key }), values, history)
    })
}

// Dados de exemplo para a prévia da tela de configurações.
function sample(keys, devices) {
    var values = {}, history = {}
    var levels = [34, 62, 88, 47, 73, 96, 21]
    var n = 0
    panelSensors(keys, devices).forEach(function (id) {
        var level = levels[n++ % levels.length]
        var rate = /(download|upload|read|write)$/.test(id)
        var value = /totalVram$/.test(id) ? 100 : rate ? level * 30000 : level
        values[id] = value
        history[id] = []
        for (var i = 0; i < 30; i++)
            history[id].push(Math.max(0, value * (0.7 + 0.3 * Math.sin(i / 3 + n))))
    })
    return { values: values, history: history }
}
