pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Monitor principal: es donde se dibujan la barra y sus paneles, y donde empieza el foco.
// El nombre se guarda en ~/.local/share/pikson/principal (propio de cada equipo, fuera del repositorio).
// Si no hay ninguno guardado, se usa el primero que da Quickshell.
Singleton {
    id: root

    property string name: ""
    readonly property var screen: pick(name, Quickshell.screens)

    function pick(n, list) {
        for (var i = 0; i < list.length; i++) {
            if (list[i].name === n)
                return list[i]
        }
        return list.length > 0 ? list[0] : null
    }

    function setMain(n) {
        name = n
        saveProc.command = ["sh", "-c", "mkdir -p \"$HOME/.local/share/pikson\" && printf '%s\\n' \"$0\" > \"$HOME/.local/share/pikson/principal\"", n]
        saveProc.running = true
        focusOn(n)
    }

    function focusOn(n) {
        if (n === "")
            return
        focusProc.command = ["hyprctl", "dispatch", "focusmonitor", n]
        focusProc.running = true
    }

    Process {
        id: readProc
        command: ["sh", "-c", "cat \"$HOME/.local/share/pikson/principal\" 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.name = this.text.trim()
                focusTimer.start()
            }
        }
    }

    Process {
        id: saveProc
    }

    Process {
        id: focusProc
    }

    Timer {
        id: focusTimer
        interval: 1500
        onTriggered: root.focusOn(root.name)
    }

    Component.onCompleted: readProc.running = true
}
