pragma Singleton

import Quickshell
import Quickshell.Wayland
import QtQuick

// Muestra, sobre cada monitor real, su número y su nombre durante unos segundos.
// Se usa desde el panel de Pantallas: Identify.flash([{ name, n, desc, res }, ...])
Singleton {
    id: root

    property bool show: false
    property var items: []

    function find(name) {
        for (var i = 0; i < items.length; i++) {
            if (items[i].name === name)
                return items[i]
        }
        return null
    }

    function flash(list) {
        items = list
        show = true
        hideTimer.restart()
    }

    Timer {
        id: hideTimer
        interval: 4000
        onTriggered: root.show = false
    }

    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            id: win
            required property var modelData
            readonly property var info: root.find(win.modelData.name)

            screen: win.modelData
            visible: root.show && win.info !== null
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "identify"
            implicitWidth: 380
            implicitHeight: 250
            mask: Region {}

            Rectangle {
                anchors.fill: parent
                radius: Theme.radius
                color: Theme.bgPopup
                border.color: Theme.accent
                border.width: 2

                Column {
                    anchors.centerIn: parent
                    width: parent.width - 32
                    spacing: 6

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: win.info ? String(win.info.n) : ""
                        color: Theme.accent
                        font.family: Theme.fontUi
                        font.pixelSize: 96
                        font.bold: true
                    }

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: win.info ? win.info.name : ""
                        color: Theme.fg
                        font.family: Theme.fontUi
                        font.pixelSize: 20
                        font.bold: true
                    }

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: win.info ? win.info.res : ""
                        color: Theme.fgMuted
                        font.family: Theme.fontUi
                        font.pixelSize: 13
                    }

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: win.info ? win.info.desc : ""
                        color: Theme.fgMuted
                        font.family: Theme.fontUi
                        font.pixelSize: 11
                    }
                }
            }
        }
    }
}
