pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Fondo de cada monitor. Se guarda en ~/.local/share/pikson/fondos
// (una línea por monitor: NOMBRE, tabulador, RUTA). Las imágenes se buscan en ~/Pictures/Fondos.
Singleton {
    id: root

    property var map: ({})
    property var files: []

    function srcFor(name) {
        var p = map[name]
        if (p && p !== "")
            return "file://" + p
        return Qt.resolvedUrl("wallpaper.jpg")
    }

    function setFor(name, path) {
        var m = {}
        for (var k in map)
            m[k] = map[k]
        if (path === "")
            delete m[name]
        else
            m[name] = path
        map = m
        var lines = []
        for (var n in m)
            lines.push(n + "\t" + m[n])
        saveProc.command = ["sh", "-c", "mkdir -p \"$HOME/.local/share/pikson\" && printf '%s' \"$0\" > \"$HOME/.local/share/pikson/fondos\"", lines.join("\n") + (lines.length > 0 ? "\n" : "")]
        saveProc.running = true
    }

    function rescan() {
        scanProc.running = true
    }

    Process {
        id: readProc
        command: ["sh", "-c", "cat \"$HOME/.local/share/pikson/fondos\" 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                var m = {}
                var ls = this.text.split("\n")
                for (var i = 0; i < ls.length; i++) {
                    var t = ls[i].indexOf("\t")
                    if (t > 0)
                        m[ls[i].substring(0, t)] = ls[i].substring(t + 1)
                }
                root.map = m
            }
        }
    }

    Process {
        id: scanProc
        command: ["sh", "-c", "d=\"$HOME/Pictures/Fondos\"; mkdir -p \"$d\"; find \"$d\" -maxdepth 1 -type f \\( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' \\) | sort"]
        stdout: StdioCollector {
            onStreamFinished: {
                var out = []
                var ls = this.text.split("\n")
                for (var i = 0; i < ls.length; i++) {
                    if (ls[i] !== "")
                        out.push(ls[i])
                }
                root.files = out
            }
        }
    }

    Process {
        id: saveProc
    }

    Component.onCompleted: {
        readProc.running = true
        scanProc.running = true
    }
}
