// Desk LED Display — the top bar as separate islands, the ones with digits built like
// a digital clock: a housing, an LED glass let into it, and key caps beside it.
// One widget, three modes (Plasmoid.configuration.mode):
//   clock   time and date; keys: CAL (calendar), 24H, SEC, DATE
//   stats   CPU / RAM / GPUs / network, click a reading for its details; keys: MON, INFO, GPU, NET
//   gap     an empty 18 px, kept between an island that grows and its neighbour
//   island  draws a housing (with glass=true, an LED glass too) under the next `span` widgets
import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import QtQuick.Shapes
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.workspace.calendar as PlasmaCalendar
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root

    readonly property string mode: Plasmoid.configuration.mode
    readonly property var cfg: Plasmoid.configuration
    readonly property color lit: "#ff3a22"      // a lit segment
    readonly property color dim: "#b02a1a"      // labels
    readonly property color ghost: "#2b0b07"    // an unlit segment, just visible
    readonly property string seg7: "DSEG7 Classic"
    readonly property string seg14: "DSEG14 Classic"
    property date now: new Date()
    property string selected: "cpu"             // which reading the popup shows

    readonly property var groups: ({
        "cpu":  { title: "CPU",  ids: ["cpu/all/usage", "cpu/all/averageTemperature", "cpu/all/maximumTemperature", "cpu/all/averageFrequency", "cpu/all/maximumFrequency", "cpu/loadaverages/loadaverage1", "cpu/loadaverages/loadaverage5", "cpu/loadaverages/loadaverage15", "cpu/all/coreCount", "cpu/all/cpuCount"] },
        "ram":  { title: "MEMORY", ids: ["memory/physical/usedPercent", "memory/physical/used", "memory/physical/application", "memory/physical/cache", "memory/physical/free", "memory/physical/total", "memory/swap/used", "memory/swap/total"] },
        "gpu0": { title: "GPU 0", nameId: "gpu/gpu0/name", ids: ["gpu/gpu0/usage", "gpu/gpu0/usedVram", "gpu/gpu0/totalVram", "gpu/gpu0/temperature", "gpu/gpu0/power", "gpu/gpu0/coreFrequency", "gpu/gpu0/memoryFrequency"] },
        "gpu1": { title: "GPU 1", nameId: "gpu/gpu1/name", ids: ["gpu/gpu1/usage", "gpu/gpu1/usedVram", "gpu/gpu1/totalVram", "gpu/gpu1/temperature", "gpu/gpu1/power", "gpu/gpu1/coreFrequency", "gpu/gpu1/memoryFrequency"] },
        "net":  { title: "NETWORK", ids: ["network/all/download", "network/all/upload", "network/all/totalDownload", "network/all/totalUpload"] }
    })

    function show(what) {
        if (root.expanded && root.selected === what) {
            root.expanded = false
        } else {
            root.selected = what
            root.expanded = true
        }
    }

    Timer {
        interval: 1000; running: root.mode === "clock"; repeat: true; triggeredOnStart: true
        onTriggered: root.now = new Date()
    }
    P5Support.DataSource {
        id: runner
        engine: "executable"
        onNewData: (source, data) => disconnectSource(source)
        function run(cmd) { connectSource(cmd) }
    }
    // day / night: the mode file is written by ~/.local/bin/desk-theme
    property bool night: false
    readonly property string deskTheme: "$HOME/.local/bin/desk-theme"
    P5Support.DataSource {
        id: modeReader
        engine: "executable"
        onNewData: (source, data) => { root.night = (data["stdout"] || "").trim() === "dark"; disconnectSource(source) }
        function read() { connectSource(root.deskTheme + " status") }
    }
    onExpandedChanged: if (expanded && mode === "clock") modeReader.read()
    Timer { interval: 2500; running: root.mode === "night"; repeat: true; triggeredOnStart: true; onTriggered: modeReader.read() }

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    toolTipMainText: mode === "night" ? (root.night ? "Night look — click for day" : "Day look — click for night") : mode === "clock" ? Qt.formatDate(root.now, "dddd, d MMMM yyyy") : mode === "stats" ? "Click a reading for its details" : ""
    toolTipSubText: ""

    // ---- shared pieces -------------------------------------------------

    // the LED glass: a dark window let into the housing, its lower lip catching the light
    component Glass: Item {
        property alias radius: pane.radius
        Rectangle {
            anchors.fill: parent; anchors.margins: -1; radius: pane.radius + 1
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#0a0908" }
                GradientStop { position: 1.0; color: "#6a635c" }
            }
        }
        Rectangle {
            id: pane
            anchors.fill: parent; radius: 4
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#070302" }
                GradientStop { position: 1.0; color: "#140705" }
            }
        }
    }
    // the housing: a dark moulded body standing off the desk, lit from above
    component Housing: Item {
        Rectangle {
            id: body
            anchors.fill: parent; radius: 9
            border.color: "#0e0c0b"; border.width: 1
            gradient: Gradient {
                GradientStop { position: 0.0;  color: "#57514b" }
                GradientStop { position: 0.08; color: "#403b36" }
                GradientStop { position: 0.92; color: "#2b2724" }
                GradientStop { position: 1.0;  color: "#1c1917" }
            }
            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true; shadowColor: "#000000"; shadowOpacity: 0.55
                shadowBlur: 0.6; shadowVerticalOffset: 3; shadowHorizontalOffset: 0
                autoPaddingEnabled: true
            }
        }
    }
    // a key cap with its lamp
    component KeyCap: MouseArea {
        id: key
        property string label
        property bool on: false
        property real kh: 18
        implicitWidth: Math.round(kh * 2.5); implicitHeight: kh
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        Rectangle {
            anchors.fill: parent; anchors.topMargin: key.pressed ? 1 : 0
            radius: 3
            border.color: "#0d0b0a"; border.width: 1
            gradient: Gradient {
                GradientStop { position: 0.0; color: key.pressed ? "#34302c" : key.containsMouse ? "#6a635c" : "#5a544e" }
                GradientStop { position: 1.0; color: key.pressed ? "#2a2623" : "#3a3531" }
            }
            Rectangle {   // the lamp
                width: Math.max(3, Math.round(key.kh * 0.2)); height: width; radius: width / 2
                anchors.left: parent.left; anchors.leftMargin: Math.round(key.kh * 0.28)
                anchors.verticalCenter: parent.verticalCenter
                color: key.on ? "#ff4326" : "#3a1009"
                border.color: key.on ? "#ff9a80" : "#1a0705"; border.width: key.on ? 0 : 1
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left; anchors.leftMargin: Math.round(key.kh * 0.68)
                text: key.label; color: key.on ? "#e9e1d6" : "#b0a79b"
                font.pixelSize: Math.max(7, Math.round(key.kh * 0.46)); font.bold: true; font.letterSpacing: 0.6
            }
        }
    }
    component Glow: MultiEffect {
        shadowEnabled: true; shadowColor: "#ff2a10"
        shadowBlur: 0.35; shadowOpacity: 0.55
        shadowHorizontalOffset: 0; shadowVerticalOffset: 0
        autoPaddingEnabled: true
    }
    // a label and a ring gauge around the number, 0..100 %; click for its details
    component Meter: MouseArea {
        id: meter
        property string label
        property string what
        property real value: 0
        property real h: 20
        readonly property bool hot: containsMouse || (root.expanded && root.selected === what)
        readonly property real d: Math.round(h * 0.96)          // the ring's diameter
        readonly property real sw: Math.max(3, Math.round(h * 0.105))   // its thickness
        implicitWidth: mrow.implicitWidth
        implicitHeight: h
        Layout.alignment: Qt.AlignVCenter
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.show(what)
        RowLayout {
            id: mrow
            anchors.verticalCenter: parent.verticalCenter
            spacing: Math.round(meter.h * 0.1)
            Text {
                text: meter.label; color: meter.hot ? root.lit : root.dim
                font.pixelSize: Math.round(meter.h * 0.42); font.bold: true; font.letterSpacing: 0.5
                Layout.alignment: Qt.AlignVCenter
            }
            Item {
                implicitWidth: meter.d; implicitHeight: meter.d
                Layout.alignment: Qt.AlignVCenter
                // a ring of LED segments, open at the bottom: all of them faintly, then the lit ones
                Shape {
                    anchors.fill: parent
                    layer.enabled: true; layer.samples: 8
                    ShapePath {
                        strokeColor: "#4d150c"; strokeWidth: meter.sw; fillColor: "transparent"
                        capStyle: ShapePath.FlatCap; strokeStyle: ShapePath.DashLine; dashPattern: [0.62, 0.3]
                        PathAngleArc {
                            centerX: meter.d / 2; centerY: meter.d / 2
                            radiusX: (meter.d - meter.sw) / 2; radiusY: (meter.d - meter.sw) / 2
                            startAngle: 135; sweepAngle: 270
                        }
                    }
                    ShapePath {
                        strokeColor: root.lit; strokeWidth: meter.sw; fillColor: "transparent"
                        capStyle: ShapePath.FlatCap; strokeStyle: ShapePath.DashLine; dashPattern: [0.62, 0.3]
                        PathAngleArc {
                            centerX: meter.d / 2; centerY: meter.d / 2
                            radiusX: (meter.d - meter.sw) / 2; radiusY: (meter.d - meter.sw) / 2
                            startAngle: 135; sweepAngle: Math.max(0.01, 270 * Math.min(100, meter.value) / 100)
                        }
                    }
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0
                    text: Math.round(meter.value); color: root.lit
                    font.family: root.seg7; font.bold: true
                    // smaller with more digits, so the ring keeps clear of them
                    font.pixelSize: Math.round(meter.h * (meter.value >= 99.5 ? 0.22 : meter.value >= 9.5 ? 0.3 : 0.38))
                }
            }
            Text {
                text: "%"; color: meter.hot ? root.lit : root.dim
                font.pixelSize: Math.round(meter.h * 0.4); font.bold: true
                Layout.alignment: Qt.AlignBottom
                Layout.bottomMargin: Math.round(meter.h * 0.1)
                Layout.leftMargin: -Math.round(meter.h * 0.1)
            }
        }
    }

    // ---- clock ----------------------------------------------------------
    Component {
        id: clockCompact
        Item {
            id: cc
            readonly property real hh: Math.max(22, height - 2)          // the housing's height
            readonly property real bz: Math.round(hh * 0.11)             // its rim round the glass
            readonly property real gh: hh - 2 * bz                       // the glass's height
            readonly property string t12: Qt.formatTime(root.now, "hh:mm ap")
            Layout.minimumWidth: chouse.width + 10
            Layout.preferredWidth: chouse.width + 10
            Layout.fillHeight: true
            Housing {
                id: chouse
                anchors.centerIn: parent
                height: cc.hh
                width: cc.bz + cglass.width + cc.bz
            }
            Glass {
                id: cglass
                x: chouse.x + cc.bz; y: chouse.y + cc.bz
                height: cc.gh
                width: crow.implicitWidth + Math.round(cc.gh * 0.5)
            }
            MouseArea {   // the whole display opens the calendar
                anchors.fill: chouse
                cursorShape: Qt.PointingHandCursor
                onClicked: root.expanded = !root.expanded
            }
            RowLayout {
                id: crow
                anchors.centerIn: cglass
                spacing: Math.round(cc.gh * 0.3)
                layer.enabled: true
                layer.effect: Glow {}
                Item {
                    implicitWidth: ghostTime.implicitWidth; implicitHeight: ghostTime.implicitHeight
                    Layout.alignment: Qt.AlignVCenter
                    Text {
                        id: ghostTime; text: "88:88"; color: root.ghost
                        font.family: root.seg7; font.bold: true; font.pixelSize: Math.round(cc.gh * 0.72)
                    }
                    Text {
                        anchors.right: parent.right
                        text: root.cfg.hour24 ? Qt.formatTime(root.now, "HH:mm") : cc.t12.substring(0, 5).replace(/^0/, " ")
                        color: root.lit; font: ghostTime.font
                    }
                }
                ColumnLayout {
                    visible: root.cfg.showSeconds || !root.cfg.hour24
                    spacing: 0
                    Layout.alignment: Qt.AlignVCenter
                    Text {
                        visible: !root.cfg.hour24
                        text: cc.t12.substring(6).toUpperCase(); color: root.lit
                        font.pixelSize: Math.round(cc.gh * 0.3); font.bold: true
                    }
                    Text {
                        visible: root.cfg.showSeconds
                        text: Qt.formatTime(root.now, "ss"); color: root.lit
                        font.family: root.seg7; font.pixelSize: Math.round(cc.gh * 0.36)
                    }
                }
                Text {
                    visible: root.cfg.showDate
                    text: Qt.formatDate(root.now, "ddd dd.MM").toUpperCase(); color: root.lit
                    font.family: root.seg14; font.pixelSize: Math.round(cc.gh * 0.42)
                    Layout.alignment: Qt.AlignVCenter
                }
            }
        }
    }
    Component {
        id: clockFull
        Item {
            Layout.minimumWidth: Kirigami.Units.gridUnit * 20
            Layout.minimumHeight: Kirigami.Units.gridUnit * 18
            Layout.preferredWidth: Kirigami.Units.gridUnit * 24
            Layout.preferredHeight: Kirigami.Units.gridUnit * 20
            KeyCap {   // lamp lit = night look
                id: nightKey
                anchors.top: parent.top; anchors.right: parent.right
                anchors.margins: Kirigami.Units.smallSpacing
                kh: 22; label: "NIGHT"; on: root.night
                implicitWidth: Math.round(kh * 3.1)
                onClicked: { root.night = !root.night; runner.run(root.deskTheme + (root.night ? " dark" : " light")) }
            }
            PlasmaCalendar.MonthView {
                anchors.fill: parent
                anchors.margins: Kirigami.Units.smallSpacing
                anchors.topMargin: nightKey.height + 2 * Kirigami.Units.smallSpacing
                today: root.now
            }
        }
    }

    // ---- stats ----------------------------------------------------------
    Component {
        id: statsCompact
        Item {
            id: sc
            readonly property real hh: Math.max(22, height - 2)
            readonly property real bz: Math.round(hh * 0.11)
            readonly property real gh: hh - 2 * bz
            Layout.minimumWidth: shouse.width + 10
            Layout.preferredWidth: shouse.width + 10
            Layout.fillHeight: true

            Sensors.Sensor { id: cpu;  sensorId: "cpu/all/usage";               updateRateLimit: 1500 }
            Sensors.Sensor { id: ram;  sensorId: "memory/physical/usedPercent"; updateRateLimit: 3000 }
            Sensors.Sensor { id: gpu0; sensorId: "gpu/gpu0/usage";              updateRateLimit: 1500 }
            Sensors.Sensor { id: gpu1; sensorId: "gpu/gpu1/usage";              updateRateLimit: 1500 }
            Sensors.Sensor { id: down; sensorId: "network/all/download";        updateRateLimit: 1500 }
            Sensors.Sensor { id: up;   sensorId: "network/all/upload";          updateRateLimit: 1500 }
            // a GPU the machine does not have (or whose driver reports no usage) never
            // becomes Ready, so its meter is left out: one GPU shows as "GPU", two as GPU0 / GPU1
            readonly property bool has0: gpu0.status === Sensors.Sensor.Ready
            readonly property bool has1: gpu1.status === Sensors.Sensor.Ready

            Housing {
                id: shouse
                anchors.centerIn: parent
                height: sc.hh
                width: sc.bz + sglass.width + sc.bz
            }
            Glass {
                id: sglass
                x: shouse.x + sc.bz; y: shouse.y + sc.bz
                height: sc.gh
                width: srow.implicitWidth + Math.round(sc.gh * 0.36)
            }
            RowLayout {
                id: srow
                anchors.centerIn: sglass
                spacing: Math.round(sc.gh * 0.18)
                layer.enabled: true
                layer.effect: Glow {}

                Meter { label: "CPU";  what: "cpu";  value: cpu.value  || 0; h: sc.gh }
                Meter { label: "RAM";  what: "ram";  value: ram.value  || 0; h: sc.gh }
                Meter { label: sc.has1 ? "GPU0" : "GPU"; what: "gpu0"; value: gpu0.value || 0; h: sc.gh; visible: root.cfg.showGpu && sc.has0 }
                Meter { label: sc.has0 ? "GPU1" : "GPU"; what: "gpu1"; value: gpu1.value || 0; h: sc.gh; visible: root.cfg.showGpu && sc.has1 }
                MouseArea {
                    id: netArea
                    visible: root.cfg.showNet
                    implicitWidth: netCol.implicitWidth
                    implicitHeight: sc.gh
                    Layout.alignment: Qt.AlignVCenter
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.show("net")
                    Column {
                        id: netCol
                        anchors.verticalCenter: parent.verticalCenter
                        Text {
                            text: "▼ " + (down.formattedValue || "0 B/s"); color: root.lit
                            font.pixelSize: Math.round(sc.gh * 0.34); font.bold: true
                        }
                        Text {
                            text: "▲ " + (up.formattedValue || "0 B/s"); color: netArea.containsMouse ? root.lit : root.dim
                            font.pixelSize: Math.round(sc.gh * 0.34); font.bold: true
                        }
                    }
                }
            }
        }
    }
    Component {
        id: statsFull
        Item {
            id: sf
            readonly property var group: root.groups[root.selected] || root.groups["cpu"]
            Layout.minimumWidth: Kirigami.Units.gridUnit * 18
            Layout.preferredWidth: Kirigami.Units.gridUnit * 20
            Layout.minimumHeight: detailCol.implicitHeight + Kirigami.Units.gridUnit * 2
            Layout.preferredHeight: detailCol.implicitHeight + Kirigami.Units.gridUnit * 2
            Layout.maximumHeight: detailCol.implicitHeight + Kirigami.Units.gridUnit * 2

            // a GPU's popup is headed by the device's own name when the driver gives one
            Sensors.Sensor { id: devName; sensorId: sf.group.nameId || "" }
            Glass { anchors.fill: parent; anchors.margins: Kirigami.Units.smallSpacing }
            ColumnLayout {
                id: detailCol
                anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                anchors.margins: Kirigami.Units.gridUnit
                spacing: Kirigami.Units.smallSpacing
                layer.enabled: true
                layer.effect: Glow {}

                Text {
                    text: (sf.group.nameId && devName.value ? String(devName.value) : sf.group.title).toUpperCase(); color: root.lit
                    font.family: root.seg14; font.pixelSize: Kirigami.Units.gridUnit * 0.95
                    Layout.fillWidth: true; elide: Text.ElideRight
                    Layout.bottomMargin: Kirigami.Units.smallSpacing
                }
                Rectangle { Layout.fillWidth: true; height: 1; color: root.dim; opacity: 0.6 }
                Repeater {
                    model: sf.group.ids
                    RowLayout {
                        id: line
                        required property string modelData
                        Layout.fillWidth: true
                        Sensors.Sensor { id: sensor; sensorId: line.modelData; updateRateLimit: 1500 }
                        Text {
                            text: (sensor.shortName || sensor.name || line.modelData).toUpperCase(); color: root.dim
                            font.pixelSize: Kirigami.Units.gridUnit * 0.7; font.bold: true; font.letterSpacing: 0.5
                            Layout.fillWidth: true; elide: Text.ElideRight
                        }
                        Text {
                            text: sensor.formattedValue || "--"; color: root.lit
                            font.pixelSize: Kirigami.Units.gridUnit * 0.85; font.bold: true
                        }
                    }
                }
            }
        }
    }

    // ---- a housing under the next widgets ---------------------------------
    Component {
        id: islandCompact
        Item {
            id: isl
            readonly property real hh: Math.max(22, height - 2)
            readonly property real bz: Math.round(hh * 0.11)
            property real sibX: 0
            property real sibW: 0        // what the housing is drawn to (animated)
            property real goalW: 0       // what it is going to
            property Item target: null   // the first widget it goes under
            property bool atEdge: false  // first thing in the bar: no room kept for a rim, so it sits at the screen edge
            Layout.minimumWidth: atEdge ? 1 : 16
            Layout.preferredWidth: atEdge ? 1 : 16
            Layout.maximumWidth: atEdge ? 1 : 16
            Layout.fillHeight: true

            function sync() {
                // climb to the item the panel lays out, then take the `span` items laid out after it
                var me = isl
                while (me.parent && me.parent.children.length < 4) {
                    me = me.parent
                }
                var layout = me.parent
                if (!layout) { return }
                var kids = layout.children
                var at = -1
                for (var i = 0; i < kids.length; i++) { if (kids[i] === me) { at = i; break } }
                if (at < 0) { return }
                isl.atEdge = me.x < 6
                var left = -1, right = -1, first = null
                for (var k = at + 1, n = 0; k < kids.length && n < root.cfg.span; k++, n++) {
                    // never under a spacer or another of these displays
                    var plugin = ""
                    try { plugin = kids[k].applet.plasmoid.pluginName } catch (e) {}
                    if (plugin === "org.kde.plasma.panelspacer" || plugin === "local.deskpaper.led") { break }
                    if (!first) { first = kids[k] }
                    if (!kids[k].visible || kids[k].width < 4) { continue }
                    if (left < 0) { left = kids[k].x }
                    right = kids[k].x + kids[k].width
                }
                if (isl.target !== first) { isl.target = first }
                var w = left >= 0 ? right - left : 0
                if (left >= 0) { isl.sibX = isl.mapFromItem(layout, left, 0).x }
                if (w === isl.goalW) { return }
                // The housing first, then what it holds: when something comes, or changes a
                // lot (another program's menu), it is hidden for the moment the housing
                // takes to open, and then fades in.
                if (w > 0 && isl.target && (isl.goalW === 0 || Math.abs(w - isl.goalW) > 24)) {
                    reveal.restart()
                }
                isl.goalW = w
                isl.sibW = w
            }
            Connections {
                target: isl.target
                ignoreUnknownSignals: true
                function onWidthChanged() { isl.sync() }
                function onVisibleChanged() { isl.sync() }
                function onXChanged() { isl.sync() }
            }
            Timer { interval: 500; running: true; repeat: true; triggeredOnStart: true; onTriggered: isl.sync() }
            SequentialAnimation {
                id: reveal
                PropertyAction { target: isl.target; property: "opacity"; value: 0 }
                PauseAnimation { duration: 170 }
                NumberAnimation { target: isl.target; property: "opacity"; to: 1; duration: 200; easing.type: Easing.OutCubic }
            }
            Behavior on sibW { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
            Housing {
                id: ihouse
                visible: opacity > 0
                opacity: isl.goalW > 0 ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 160 } }
                x: isl.sibX - isl.bz - 5
                width: isl.sibW + 2 * (isl.bz + 5)
                height: isl.hh
                anchors.verticalCenter: parent.verticalCenter
            }
            Glass {
                visible: ihouse.visible && root.cfg.glass
                opacity: ihouse.opacity
                anchors.fill: ihouse; anchors.margins: isl.bz
            }
        }
    }

    // ---- a fixed gap, so an island never runs into the next one -------------
    Component {
        id: gapCompact
        Item {
            Layout.minimumWidth: 18; Layout.preferredWidth: 18; Layout.maximumWidth: 18
            Layout.fillHeight: true
        }
    }
    // ---- day / night switch: a small lamp key of its own ---------------------
    Component {
        id: nightCompact
        MouseArea {
            id: nk
            readonly property real hh: Math.max(22, height - 2)
            readonly property real bz: Math.round(hh * 0.11)
            Layout.minimumWidth: hh + 10; Layout.preferredWidth: hh + 10; Layout.maximumWidth: hh + 10
            Layout.fillHeight: true
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { root.night = !root.night; runner.run(root.deskTheme + (root.night ? " dark" : " light")) }
            Housing { id: nhouse; anchors.centerIn: parent; width: nk.hh; height: nk.hh }
            Glass { anchors.fill: nhouse; anchors.margins: nk.bz }
            Kirigami.Icon {
                anchors.centerIn: nhouse
                width: Math.round(nk.hh * 0.46); height: width
                source: root.night ? "weather-clear-night-symbolic" : "weather-clear-symbolic"
                isMask: true
                color: nk.pressed ? root.dim : root.lit
                opacity: nk.containsMouse ? 1 : 0.85
                layer.enabled: true
                layer.effect: Glow {}
            }
        }
    }
    Component { id: emptyFull; Item {} }

    compactRepresentation: mode === "stats" ? statsCompact : (mode === "island" || mode === "glass") ? islandCompact : mode === "gap" ? gapCompact : mode === "night" ? nightCompact : clockCompact
    fullRepresentation: mode === "stats" ? statsFull : (mode === "island" || mode === "glass" || mode === "gap" || mode === "night") ? emptyFull : clockFull
}
