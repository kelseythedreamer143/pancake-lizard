import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris

ShellRoot {
	id: root

	PanelWindow {
		id: bar
		visible: true

		anchors {
			left: true
			right: true
			top: true
		}

		exclusiveZone: 32

		implicitWidth: 1920
		implicitHeight: 28

		color: "#1a1028"

		SystemClock {
			id: clock
			precision: SystemClock.Minutes
		}

		Rectangle {
			anchors.fill: parent
			color: "#1a1028"

			RowLayout {
				anchors.fill: parent
				anchors.leftMargin: 10
				anchors.rightMargin: 10

				// Left: MPRIS
				RowLayout {
					Layout.fillWidth: true
					Layout.maximumWidth: bar.width * 0.4

					Repeater {
						model: Mpris.players

						Text {
							required property var modelData
							color: "#e8a838"
							text: modelData.trackTitle
								? (modelData.trackArtist || "Unknown") + " - " + modelData.trackTitle
								: ""
							font.family: "Liberation Mono"
							font.pixelSize: 13
							elide: Text.ElideRight
							visible: text !== ""
						}
					}
				}

				// Middle: Clock
				Text {
					Layout.alignment: Qt.AlignCenter
					color: "#d0c8c0"
					font.family: "Liberation Mono"
					font.pixelSize: 13
					text: Qt.formatDateTime(clock.date, "hh:mm")
				}

				// Right: OS
				Text {
					color: "#d0c8c0"
					text: "Gentoo Linux"
					font.family: "Liberation Mono"
					font.pixelSize: 13
					Layout.alignment: Qt.AlignRight
				}
			}
		}
	}
}
