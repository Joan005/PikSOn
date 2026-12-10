import Quickshell
import Quickshell.Wayland
import QtQuick

// Un fondo por monitor; la imagen de cada uno la decide Wallpapers.qml
Variants {
	model: Quickshell.screens

	PanelWindow {
		id: win
		required property var modelData
		screen: modelData
		WlrLayershell.layer: WlrLayer.Background
		WlrLayershell.namespace: "wallpaper"
		exclusionMode: ExclusionMode.Ignore
		anchors {
			top: true
			bottom: true
			left: true
			right: true
		}
		color: "#1e1e2e"

		Image {
			anchors.fill: parent
			source: Wallpapers.srcFor(win.modelData.name)
			sourceSize.width: 2560
			sourceSize.height: 2560
			fillMode: Image.PreserveAspectCrop
			asynchronous: true
		}
	}
}
