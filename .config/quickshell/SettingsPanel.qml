import Quickshell
import Quickshell.Io
import QtQuick

PopupWindow {
    id: panel

    signal closeRequested()

    implicitWidth: (660) * Theme.k

    implicitHeight: (700) * Theme.k

    color: "transparent"

    readonly property real stageW: 624

    readonly property real stageH: 250

    property var mons: []

    property int sel: 0

    property string pendRes: ""

    property string pendRate: ""

    property real pendScale: 1.0

    property int pendX: 0

    property int pendY: 0

    property int pendTr: 0

    property string status: ""

    property bool confirming: false

    property string tab: "pantallas"

    property bool reverting: false

    property bool savePending: false

    property int countdown: 15

    property var prev: null

    property int refIdx: -1

    property var lastReq: null

    property real fx0: 0

    property real fy0: 0

    property real ffac: 0.1

    onPendTrChanged: recalcFrame()

    onPendScaleChanged: recalcFrame()

    onPendResChanged: recalcFrame()

    readonly property var cur: (sel >= 0 && sel < mons.length) ? mons[sel] : null

    readonly property var resOptions: cur ? sortRes(cur.resList) : []

    readonly property var rateOptions: (cur && cur.modes[pendRes]) ? cur.modes[pendRes] : []

    readonly property var scaleOptions: [1.0, 1.25, 1.5, 1.75, 2.0]

    readonly property bool dirty: cur !== null && (pendRes !== cur.w + "x" + cur.h || Math.abs(parseFloat(pendRate) - cur.rate) > 0.5 || Math.abs(pendScale - cur.scale) > 0.001 || pendX !== cur.x || pendY !== cur.y || pendTr !== cur.transform)

    function dimsOf(i) {
        var m = mons[i]
        var w = m.w
        var h = m.h
        var tr = m.transform
        var sc = m.scale
        if (i === sel) {
            var wh = pendRes.split("x")
            if (wh.length === 2) {
                w = parseInt(wh[0])
                h = parseInt(wh[1])
            }
            tr = pendTr
            sc = pendScale
        }
        var swap = (tr % 2) === 1
        return { w: (swap ? h : w) / sc, h: (swap ? w : h) / sc }
    }

    function posOf(i) {
        if (i === sel)
            return { x: pendX, y: pendY }
        return { x: mons[i].x, y: mons[i].y }
    }

    function recalcFrame() {
        if (mons.length === 0)
            return
        var x0 = 1e9
        var y0 = 1e9
        var x1 = -1e9
        var y1 = -1e9
        var mw = 0
        var mh = 0
        for (var i = 0; i < mons.length; i++) {
            var m = mons[i]
            var dd = dimsOf(i)
            var w = dd.w
            var h = dd.h
            x0 = Math.min(x0, m.x)
            y0 = Math.min(y0, m.y)
            x1 = Math.max(x1, m.x + w)
            y1 = Math.max(y1, m.y + h)
            mw = Math.max(mw, w)
            mh = Math.max(mh, h)
        }
        x0 -= mw * 0.35
        x1 += mw * 0.35
        y0 -= mh * 0.35
        y1 += mh * 0.35
        var W = x1 - x0
        var H = y1 - y0
        var f = Math.min((stageW - 20) / W, (stageH - 20) / H)
        ffac = f
        fx0 = x0 - ((stageW - W * f) / 2) / f
        fy0 = y0 - ((stageH - H * f) / 2) / f
    }

    function sortRes(list) {
        var a = list.slice()
        a.sort(function (p, q) {
            var pp = p.split("x")
            var qq = q.split("x")
            return parseInt(qq[0]) * parseInt(qq[1]) - parseInt(pp[0]) * parseInt(pp[1])
        })
        return a
    }

    function nearestRate(list, target) {
        var best = ""
        var bd = 1e9
        for (var i = 0; i < list.length; i++) {
            var d = Math.abs(parseFloat(list[i]) - target)
            if (d < bd) {
                bd = d
                best = list[i]
            }
        }
        return best
    }

    function maxRate(list) {
        var best = ""
        var bv = -1
        for (var i = 0; i < list.length; i++) {
            var v = parseFloat(list[i])
            if (v > bv) {
                bv = v
                best = list[i]
            }
        }
        return best
    }

    function rateLabel(r) {
        var f = parseFloat(r)
        var near = Math.abs(f - Math.round(f)) < 0.05
        return (near ? String(Math.round(f)) : f.toFixed(2)) + " Hz"
    }

    function syncSel() {
        if (!cur)
            return
        pendRes = cur.w + "x" + cur.h
        pendRate = nearestRate(cur.modes[pendRes] || [], cur.rate)
        pendScale = cur.scale
        pendX = cur.x
        pendY = cur.y
        pendTr = cur.transform
        ensureRef()
        recalcFrame()
    }

    function ensureRef() {
        if (mons.length < 2) {
            refIdx = -1
            return
        }
        if (refIdx < 0 || refIdx >= mons.length || refIdx === sel)
            refIdx = (sel === 0) ? 1 : 0
    }

    function isMain(i) {
        if (i < 0 || i >= mons.length || !Principal.screen)
            return false
        return mons[i].name === Principal.screen.name
    }

    function pickMonitor(i) {
        if (i === sel)
            return
        sel = i
        syncSel()
    }

    function selectRes(r) {
        pendRes = r
        var list = cur.modes[r] || []
        pendRate = maxRate(list)
    }

    function snapSelected() {
        if (mons.length < 2 || !cur)
            return
        var d = dimsOf(sel)
        var x = pendX
        var y = pendY
        var T = 60
        var bestX = x
        var bestY = y
        var bdx = T + 1
        var bdy = T + 1
        var i
        for (i = 0; i < mons.length; i++) {
            if (i === sel)
                continue
            var o = mons[i]
            var od = dimsOf(i)
            var cx = [o.x - d.w, o.x + od.w, o.x, o.x + od.w - d.w]
            var cy = [o.y - d.h, o.y + od.h, o.y, o.y + od.h - d.h]
            for (var a = 0; a < 4; a++) {
                var ddx = Math.abs(cx[a] - x)
                if (ddx < bdx) {
                    bdx = ddx
                    bestX = cx[a]
                }
                var ddy = Math.abs(cy[a] - y)
                if (ddy < bdy) {
                    bdy = ddy
                    bestY = cy[a]
                }
            }
        }
        pendX = Math.round(bestX)
        pendY = Math.round(bestY)
        fixOverlap()
    }

    // Si el monitor elegido pisa a otro, lo empuja fuera por el lado más corto.

    function fixOverlap() {
        if (!cur)
            return
        var d = dimsOf(sel)
        var x = pendX
        var y = pendY
        for (var i = 0; i < mons.length; i++) {
            if (i === sel)
                continue
            var p = mons[i]
            var pd = dimsOf(i)
            var ox = Math.min(x + d.w, p.x + pd.w) - Math.max(x, p.x)
            var oy = Math.min(y + d.h, p.y + pd.h) - Math.max(y, p.y)
            if (ox > 0 && oy > 0) {
                if (ox < oy)
                    x += (x + d.w / 2 < p.x + pd.w / 2) ? -ox : ox
                else
                    y += (y + d.h / 2 < p.y + pd.h / 2) ? -oy : oy
            }
        }
        pendX = Math.round(x)
        pendY = Math.round(y)
    }

    // Coloca el monitor elegido pegado a otro, por el lado indicado y centrado en ese borde.

    function placeNear(side) {
        if (!cur || refIdx < 0 || refIdx >= mons.length || refIdx === sel)
            return
        var d = dimsOf(sel)
        var r = mons[refIdx]
        var rd = dimsOf(refIdx)
        var x = 0
        var y = 0
        if (side === "up") {
            x = r.x + (rd.w - d.w) / 2
            y = r.y - d.h
        } else if (side === "down") {
            x = r.x + (rd.w - d.w) / 2
            y = r.y + rd.h
        } else if (side === "left") {
            x = r.x - d.w
            y = r.y + (rd.h - d.h) / 2
        } else {
            x = r.x + rd.w
            y = r.y + (rd.h - d.h) / 2
        }
        pendX = Math.round(x)
        pendY = Math.round(y)
        fixOverlap()
    }

    function gotList(text) {
        var arr = []
        try {
            arr = JSON.parse(text)
        } catch (e) {
            arr = []
        }
        var out = []
        for (var i = 0; i < arr.length; i++) {
            var m = arr[i]
            var modes = {}
            var resList = []
            var am = m.availableModes || []
            for (var j = 0; j < am.length; j++) {
                var mm = /^(\d+)x(\d+)@([\d.]+)Hz$/.exec(am[j])
                if (!mm)
                    continue
                var r = mm[1] + "x" + mm[2]
                if (!modes[r]) {
                    modes[r] = []
                    resList.push(r)
                }
                modes[r].push(mm[3])
            }
            out.push({
                name: m.name,
                desc: m.description || m.name,
                w: m.width,
                h: m.height,
                rate: m.refreshRate,
                x: m.x,
                y: m.y,
                scale: m.scale,
                transform: m.transform || 0,
                modes: modes,
                resList: resList
            })
        }
        mons = out
        if (sel >= out.length)
            sel = 0
        syncSel()
        recalcFrame()
        if (lastReq) {
            var got = null
            for (var k = 0; k < out.length; k++) {
                if (out[k].name === lastReq.name)
                    got = out[k]
            }
            if (got) {
                var msg = []
                if (got.transform !== lastReq.tr)
                    msg.push("rotación " + (got.transform * 90) + "° (pedida " + (lastReq.tr * 90) + "°)")
                if (got.x !== lastReq.x || got.y !== lastReq.y)
                    msg.push("posición " + got.x + ", " + got.y + " (pedida " + lastReq.x + ", " + lastReq.y + ")")
                if (msg.length > 0)
                    status = "Hyprland ha aplicado: " + msg.join("; ")
            }
            lastReq = null
        }
        if (savePending) {
            savePending = false
            saveFile()
        }
    }

    function saveFile() {
        var lines = ["-- Generado por el panel de Pantallas de Quickshell. No lo edite a mano."]
        for (var i = 0; i < mons.length; i++) {
            var m = mons[i]
            var rate = nearestRate(m.modes[m.w + "x" + m.h] || [], m.rate)
            if (rate === "")
                rate = m.rate.toFixed(2)
            var sc = String(Math.round(m.scale * 100) / 100)
            var s = "hl.monitor({ output = \"" + m.name + "\", mode = \"" + m.w + "x" + m.h + "@" + rate + "\", position = \"" + m.x + "x" + m.y + "\", scale = \"" + sc + "\""
            if (m.transform !== 0)
                s += ", transform = " + m.transform
            s += " })"
            lines.push(s)
        }
        saveProc.command = ["sh", "-c", "mkdir -p \"$HOME/.config/hypr\" && printf '%s\\n' \"$0\" > \"$HOME/.config/hypr/monitors.lua\" && echo ok", lines.join("\n")]
        saveProc.running = true
    }

    // Muestra durante unos segundos, sobre cada monitor real, su número y su nombre.

    function identify() {
        var list = []
        for (var i = 0; i < mons.length; i++) {
            var m = mons[i]
            list.push({
                name: m.name,
                n: i + 1,
                desc: m.desc,
                main: isMain(i),
                res: m.w + "×" + m.h + " @ " + Math.round(m.rate) + " Hz"
            })
        }
        Identify.flash(list)
    }

    function runSet(name, mode, pos, scale, tr) {
        setProc.command = ["sh", "-c", "$HOME/.config/quickshell/scripts/monitor-set.sh \"$0\" \"$1\" \"$2\" \"$3\" \"$4\"", name, mode, pos, String(scale), String(tr)]
        setProc.running = true
    }

    function applyChange() {
        if (!cur)
            return
        status = ""
        var pr = nearestRate(cur.modes[cur.w + "x" + cur.h] || [], cur.rate)
        if (pr === "")
            pr = cur.rate.toFixed(2)
        prev = {
            name: cur.name,
            mode: cur.w + "x" + cur.h + "@" + pr,
            pos: cur.x + "x" + cur.y,
            scale: cur.scale,
            tr: cur.transform
        }
        reverting = false
        lastReq = { name: cur.name, x: pendX, y: pendY, tr: pendTr }
        runSet(cur.name, pendRes + "@" + pendRate, pendX + "x" + pendY, pendScale, pendTr)
    }

    function revertNow() {
        lastReq = null
        if (!prev) {
            confirming = false
            return
        }
        confirming = false
        reverting = true
        runSet(prev.name, prev.mode, prev.pos, prev.scale, prev.tr)
    }

    function keepNow() {
        confirming = false
        prev = null
        status = "Guardando…"
        savePending = true
        listProc.running = true
    }

    function setDone(t) {
        if (t === "ok") {
            status = ""
            if (reverting) {
                reverting = false
                confirming = false
                prev = null
            } else {
                confirming = true
                countdown = 15
            }
        } else {
            status = t
            if (reverting) {
                reverting = false
                confirming = false
            } else {
                prev = null
            }
        }
        refreshTimer.restart()
    }

    onVisibleChanged: {
        if (visible)
            listProc.running = true
    }

    component Pill: Rectangle {
        id: pill
        property string label: ""
        property bool active: false
        signal clicked()
        implicitWidth: pt.implicitWidth + 22
        implicitHeight: 26
        radius: 13
        color: pill.active ? Theme.accent : "transparent"
        border.color: pill.active ? Theme.accent : Theme.line
        border.width: 1

        Text {
            id: pt
            anchors.centerIn: parent
            text: pill.label
            color: pill.active ? Theme.fgOnAccent : Theme.fg
            font.family: Theme.fontUi
            font.pixelSize: 11
        }

        MouseArea {
            anchors.fill: parent
            onClicked: pill.clicked()
        }
    }

    Process {
        id: listProc
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector {
            onStreamFinished: panel.gotList(this.text)
        }
    }

    Process {
        id: setProc
        stdout: StdioCollector {
            onStreamFinished: panel.setDone(this.text.trim())
        }
    }

    Process {
        id: saveProc
        stdout: StdioCollector {
            onStreamFinished: {
                var t = this.text.trim()
                panel.status = t === "ok" ? "Guardado en ~/.config/hypr/monitors.lua" : "No se pudo guardar: " + t
            }
        }
    }

    Timer {
        id: refreshTimer
        interval: 700
        onTriggered: listProc.running = true
    }

    Timer {
        interval: 1000
        repeat: true
        running: panel.confirming
        onTriggered: {
            panel.countdown -= 1
            if (panel.countdown <= 0)
                panel.revertNow()
        }
    }

    // todo el contenido se dibuja ampliado a Theme.k (ver Theme.qml)
    Scaled {
        Rectangle {
            anchors.fill: parent
            color: Theme.bgPopup
            radius: Theme.radius
            border.color: Theme.line
            border.width: 1
    
            Column {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12
    
                Item {
                    width: parent.width
                    height: hdr.implicitHeight
    
                    Column {
                        id: hdr
                        anchors.left: parent.left
                        spacing: 2
    
                        Text {
                            text: "Pantallas"
                            color: Theme.accent
                            font.family: Theme.fontUi
                            font.pixelSize: 15
                            font.bold: true
                        }
    
                        Text {
                            text: panel.mons.length > 1 ? "Elija una pantalla. Arrástrelas o use «Colocar junto a»." : "Elija una pantalla para cambiar su configuración."
                            color: Theme.fgMuted
                            font.family: Theme.fontUi
                            font.pixelSize: 11
                        }
                    }
    
                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8
                        visible: panel.mons.length > 0
    
                        Pill {
                            label: "Pantallas"
                            active: panel.tab === "pantallas"
                            onClicked: panel.tab = "pantallas"
                        }
    
                        Pill {
                            label: "Fondos"
                            active: panel.tab === "fondos"
                            onClicked: {
                                panel.tab = "fondos"
                                Wallpapers.rescan()
                            }
                        }
    
                        Pill {
                            visible: panel.cur !== null && panel.tab === "pantallas"
                            label: panel.isMain(panel.sel) ? "★ Es el principal" : "★ Hacer principal"
                            active: panel.isMain(panel.sel)
                            onClicked: if (!panel.isMain(panel.sel)) Principal.setMain(panel.cur.name)
                        }
    
                        Pill {
                            visible: panel.tab === "pantallas"
                            label: "Identificar"
                            onClicked: panel.identify()
                        }
                    }
                }
    
                Column {
                    width: parent.width
                    spacing: 12
                    visible: panel.tab === "pantallas"
    
                Rectangle {
                    id: stage
                    clip: true
                    width: panel.stageW
                    height: panel.stageH
                    radius: 10
                    color: "#33000000"
                    border.color: Theme.line
                    border.width: 1
    
                    Text {
                        anchors.centerIn: parent
                        visible: panel.mons.length === 0
                        text: "Sin datos de pantallas"
                        color: Theme.fgMuted
                        font.family: Theme.fontUi
                        font.pixelSize: 12
                    }
    
                    Repeater {
                        model: panel.mons
    
                        delegate: Rectangle {
                            id: mon
                            required property var modelData
                            required property int index
                            x: (panel.posOf(mon.index).x - panel.fx0) * panel.ffac
                            y: (panel.posOf(mon.index).y - panel.fy0) * panel.ffac
                            width: panel.dimsOf(mon.index).w * panel.ffac
                            height: panel.dimsOf(mon.index).h * panel.ffac
                            radius: 4
                            color: mon.index === panel.sel ? "#33e2b564" : "#808c6c4e"
                            border.color: mon.index === panel.sel ? Theme.accent : Theme.line
                            border.width: mon.index === panel.sel ? 2 : 1
                            z: mon.index === panel.sel ? 2 : 1
    
                            Column {
                                anchors.centerIn: parent
                                spacing: 0
    
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: String(mon.index + 1)
                                    color: Theme.fg
                                    font.family: Theme.fontUi
                                    font.pixelSize: 16
                                    font.bold: true
                                }
    
                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    visible: mon.width > 64
                                    text: mon.modelData.name
                                    color: Theme.fgMuted
                                    font.family: Theme.fontUi
                                    font.pixelSize: 9
                                }
                            }
    
                            Text {
                                visible: panel.isMain(mon.index)
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.margins: 3
                                text: "★"
                                color: Theme.accent
                                font.family: Theme.fontUi
                                font.pixelSize: 12
                            }
    
                            MouseArea {
                                id: dragArea
                                anchors.fill: parent
                                property real gx: 0
                                property real gy: 0
                                onPressed: (mouse) => {
                                    panel.pickMonitor(mon.index)
                                    gx = mouse.x
                                    gy = mouse.y
                                }
                                onPositionChanged: (mouse) => {
                                    if (!dragArea.pressed || panel.mons.length < 2)
                                        return
                                    var p = dragArea.mapToItem(stage, mouse.x, mouse.y)
                                    panel.pendX = Math.round(panel.fx0 + (p.x - dragArea.gx) / panel.ffac)
                                    panel.pendY = Math.round(panel.fy0 + (p.y - dragArea.gy) / panel.ffac)
                                }
                                onReleased: panel.snapSelected()
                            }
                        }
                    }
                }
    
                Text {
                    width: parent.width
                    visible: panel.cur !== null
                    elide: Text.ElideRight
                    text: panel.cur ? (String(panel.sel + 1) + " · " + panel.cur.desc + " · " + panel.cur.name + " · " + panel.cur.w + "×" + panel.cur.h + " @ " + panel.cur.rate.toFixed(0) + " Hz · posición " + panel.pendX + ", " + panel.pendY + (panel.isMain(panel.sel) ? " · ★ principal" : "")) : ""
                    color: Theme.fg
                    font.family: Theme.fontUi
                    font.pixelSize: 11
                }
    
                Row {
                    spacing: 8
                    visible: panel.cur !== null && panel.mons.length > 1
    
                    Text {
                        height: 26
                        verticalAlignment: Text.AlignVCenter
                        text: "Colocar junto a"
                        color: Theme.fgMuted
                        font.family: Theme.fontUi
                        font.pixelSize: 11
                    }
    
                    Repeater {
                        model: panel.mons.length
    
                        delegate: Pill {
                            required property int index
                            visible: index !== panel.sel
                            label: String(index + 1)
                            active: panel.refIdx === index
                            onClicked: panel.refIdx = index
                        }
                    }
    
                    Text {
                        height: 26
                        verticalAlignment: Text.AlignVCenter
                        text: "·"
                        color: Theme.fgMuted
                        font.family: Theme.fontUi
                        font.pixelSize: 11
                    }
    
                    Pill {
                        label: "↑ Arriba"
                        onClicked: panel.placeNear("up")
                    }
    
                    Pill {
                        label: "↓ Abajo"
                        onClicked: panel.placeNear("down")
                    }
    
                    Pill {
                        label: "← Izquierda"
                        onClicked: panel.placeNear("left")
                    }
    
                    Pill {
                        label: "→ Derecha"
                        onClicked: panel.placeNear("right")
                    }
                }
    
                Row {
                    width: parent.width
                    spacing: 18
                    visible: panel.cur !== null
    
                    Column {
                        width: 200
                        spacing: 6
    
                        Text {
                            text: "Resolución"
                            color: Theme.fgMuted
                            font.family: Theme.fontUi
                            font.pixelSize: 11
                        }
    
                        ListView {
                            width: 200
                            height: 130
                            clip: true
                            model: panel.resOptions
    
                            delegate: Rectangle {
                                id: resRow
                                required property var modelData
                                width: ListView.view.width
                                height: 26
                                radius: 6
                                color: panel.pendRes === resRow.modelData ? "#33e2b564" : "transparent"
    
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: parent.left
                                    anchors.leftMargin: 10
                                    text: resRow.modelData.replace("x", " × ") + (panel.cur && resRow.modelData === panel.cur.w + "x" + panel.cur.h ? "   · actual" : "")
                                    color: panel.pendRes === resRow.modelData ? Theme.accent : Theme.fg
                                    font.family: Theme.fontUi
                                    font.pixelSize: 12
                                }
    
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: panel.selectRes(resRow.modelData)
                                }
                            }
                        }
                    }
    
                    Column {
                        width: parent.width - 218
                        spacing: 8
    
                        Text {
                            text: "Frecuencia"
                            color: Theme.fgMuted
                            font.family: Theme.fontUi
                            font.pixelSize: 11
                        }
    
                        Flow {
                            width: parent.width
                            spacing: 6
    
                            Repeater {
                                model: panel.rateOptions
    
                                delegate: Pill {
                                    required property var modelData
                                    label: panel.rateLabel(modelData)
                                    active: panel.pendRate === modelData
                                    onClicked: panel.pendRate = modelData
                                }
                            }
                        }
    
                        Text {
                            text: "Escala"
                            color: Theme.fgMuted
                            font.family: Theme.fontUi
                            font.pixelSize: 11
                        }
    
                        Flow {
                            width: parent.width
                            spacing: 6
    
                            Repeater {
                                model: panel.scaleOptions
    
                                delegate: Pill {
                                    required property var modelData
                                    label: Math.round(modelData * 100) + " %"
                                    active: Math.abs(panel.pendScale - modelData) < 0.01
                                    onClicked: panel.pendScale = modelData
                                }
                            }
                        }
    
                        Text {
                            text: "Rotación"
                            color: Theme.fgMuted
                            font.family: Theme.fontUi
                            font.pixelSize: 11
                        }
    
                        Flow {
                            width: parent.width
                            spacing: 6
    
                            Repeater {
                                model: [0, 1, 2, 3]
    
                                delegate: Pill {
                                    required property var modelData
                                    label: (modelData * 90) + "°"
                                    active: panel.pendTr === modelData
                                    onClicked: panel.pendTr = modelData
                                }
                            }
                        }
                    }
                }
    
                Row {
                    spacing: 10
                    visible: panel.cur !== null
    
                    Pill {
                        visible: !panel.confirming
                        label: "Aplicar"
                        active: panel.dirty
                        onClicked: if (panel.dirty) panel.applyChange()
                    }
    
                    Pill {
                        visible: !panel.confirming && panel.dirty
                        label: "Descartar"
                        onClicked: panel.syncSel()
                    }
    
                    Text {
                        visible: panel.confirming
                        height: 26
                        verticalAlignment: Text.AlignVCenter
                        text: "¿Conservar esta configuración? Se revierte en " + panel.countdown + " s"
                        color: Theme.fg
                        font.family: Theme.fontUi
                        font.pixelSize: 11
                    }
    
                    Pill {
                        visible: panel.confirming
                        label: "Revertir"
                        onClicked: panel.revertNow()
                    }
    
                    Pill {
                        visible: panel.confirming
                        label: "Conservar y guardar"
                        active: true
                        onClicked: panel.keepNow()
                    }
                }
    
                Text {
                    width: parent.width
                    visible: panel.status !== ""
                    wrapMode: Text.WordWrap
                    text: panel.status
                    color: Theme.accent2
                    font.family: Theme.fontUi
                    font.pixelSize: 11
                }
    
                }
    
                Column {
                    width: parent.width
                    spacing: 12
                    visible: panel.tab === "fondos"
    
                    Text {
                        width: parent.width
                        wrapMode: Text.WordWrap
                        text: "Elija una pantalla y después su fondo. Las imágenes se toman de la carpeta ~/Pictures/Fondos: copie allí las que quiera y pulse «Actualizar lista»."
                        color: Theme.fgMuted
                        font.family: Theme.fontUi
                        font.pixelSize: 11
                    }
    
                    Flow {
                        width: parent.width
                        spacing: 6
    
                        Repeater {
                            model: panel.mons.length
    
                            delegate: Pill {
                                required property int index
                                label: (index + 1) + "  " + panel.mons[index].name
                                active: panel.sel === index
                                onClicked: panel.pickMonitor(index)
                            }
                        }
                    }
    
                    Row {
                        spacing: 8
    
                        Pill {
                            label: "Predeterminado"
                            active: panel.cur !== null && !Wallpapers.map[panel.cur.name]
                            onClicked: if (panel.cur) Wallpapers.setFor(panel.cur.name, "")
                        }
    
                        Pill {
                            label: "Actualizar lista"
                            onClicked: Wallpapers.rescan()
                        }
                    }
    
                    Text {
                        visible: Wallpapers.files.length === 0
                        width: parent.width
                        wrapMode: Text.WordWrap
                        text: "Todavía no hay imágenes en ~/Pictures/Fondos."
                        color: Theme.accent2
                        font.family: Theme.fontUi
                        font.pixelSize: 11
                    }
    
                    GridView {
                        width: parent.width
                        height: 380
                        clip: true
                        cellWidth: 156
                        cellHeight: 100
                        model: Wallpapers.files
    
                        delegate: Item {
                            id: th
                            required property var modelData
                            readonly property bool picked: panel.cur !== null && Wallpapers.map[panel.cur.name] === th.modelData
                            width: 150
                            height: 94
    
                            Rectangle {
                                anchors.fill: parent
                                radius: 8
                                color: "#33000000"
                                border.color: th.picked ? Theme.accent : Theme.line
                                border.width: th.picked ? 2 : 1
    
                                Image {
                                    anchors.fill: parent
                                    anchors.margins: 3
                                    source: "file://" + th.modelData
                                    sourceSize.width: 300
                                    sourceSize.height: 188
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                }
                            }
    
                            MouseArea {
                                anchors.fill: parent
                                onClicked: if (panel.cur) Wallpapers.setFor(panel.cur.name, th.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
