# Panel Monitor

A KDE Plasma 6 system monitor widget: pick what shows in your panel and how it
looks; click it to see everything (CPU, GPUs, memory, disk, network).

*Monitor de sistema para KDE Plasma 6: você escolhe o que aparece na barra e com
qual visual; ao clicar, vê tudo. A interface aparece em português quando o
sistema está em português.*

![The five panel styles and the popup, with sample data](docs/screenshot.png)

## Features

- Panel items: CPU usage and temperature, RAM, swap, each GPU, dedicated GPU
  memory and temperature, disk space and activity, network rates
- Five panel styles (bars, text, columns, rings, graph) with a live preview
- Choose and reorder the items, hide names, color by load, set the interval
- Popup with history graphs, per-core load, GPUs, disks, network, fans and SSD
  temperature
- GPUs, disks, network interfaces and fans are detected automatically
- English and Brazilian Portuguese

## Requirements

- Linux with KDE Plasma 6, including `ksystemstats` and `libksysguard`
  (developed on Plasma 6.8)

What can be shown depends on what `ksystemstats` reports for your hardware.
It was tested on a laptop with Intel integrated graphics and an NVIDIA GPU; AMD
GPUs are untested. Values your hardware does not report are left out.

## Install

    git clone https://github.com/JonathanRamosNascimento/plasma-panel-monitor.git
    cd plasma-panel-monitor
    kpackagetool6 -t Plasma/Applet -i package

Then right-click the panel → *Add Widgets* → **Panel Monitor**.

To update after pulling new changes:

    kpackagetool6 -t Plasma/Applet -u package
    systemctl --user restart plasma-plasmashell

To remove it:

    kpackagetool6 -t Plasma/Applet -r io.github.jonathanramosnascimento.panelmonitor

## Battery note

CPU, memory, network and disk are always read, so the popup graphs are already
filled when you open it. GPUs are only read when they are in the panel or while
the popup is open. On NVIDIA laptops, keeping the GPU in the panel runs
`nvidia-smi` continuously and may stop the card from sleeping. It is part of the
default panel items; uncheck it if you are on battery.

## Limitations

The layout is not adapted to vertical panels.

## Development

No scripts or build step: data comes from the KDE sensors QML module.

    python3 -B -m unittest discover -s tests
    QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests/tst_monitor.qml

The tests named `live` read the sensors of the machine running them.

Render the widget with your own sensors, or the README screenshot from sample
data:

    export QT_QPA_PLATFORM=offscreen QT_QPA_PLATFORMTHEME=kde QT_QUICK_CONTROLS_STYLE=org.kde.desktop
    qml6 tests/preview.qml -- /tmp/preview.png
    QT_SCALE_FACTOR=2 LANGUAGE=en LC_ALL=en_US.UTF-8 qml6 tests/screenshot.qml -- docs/screenshot.png

Interface strings are written in English in the code; translations live in
`package/contents/ui/i18n.js`. Code comments are in Portuguese.

## License

[MIT](LICENSE)
