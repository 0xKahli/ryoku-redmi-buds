pragma ComponentBehavior: Bound
import QtQuick
import Ryoku.PluginKit.Singletons

// Battery levels and the three noise control modes.
Item {
    id: root

    property var pluginApi
    property string density: "full"
    property real s: 1
    property real widthBudget: 320
    property bool active: false

    readonly property var service: pluginApi ? pluginApi.mainInstance : null
    readonly property bool ready: service ? service.ready : false
    readonly property var info: service ? service.info : ({})

    onActiveChanged: if (active && service) service.refresh()

    implicitWidth: root.widthBudget
    implicitHeight: col.implicitHeight + 28 * root.s

    component Cap: Text {
        color: Theme.bright
        font.family: Theme.mono
        font.pixelSize: 11 * root.s
        font.letterSpacing: 2 * root.s
        font.weight: Font.Medium
    }

    component Tile: Rectangle {
        id: tile
        property string label: ""
        property bool on: false
        signal picked()
        height: 28 * root.s
        radius: Theme.radius
        color: tile.on ? Qt.alpha(Theme.accent, 0.22) : (area.containsMouse ? Theme.hair : Theme.sheen)
        border.width: 1
        border.color: tile.on || area.containsMouse ? Theme.accent : Theme.border
        Behavior on color { ColorAnimation { duration: 120 } }
        Text {
            anchors.centerIn: parent
            text: tile.label
            color: tile.on ? Theme.accent : Theme.bright
            font.family: Theme.mono
            font.pixelSize: 10 * root.s
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.picked()
        }
    }

    Column {
        id: col
        x: 14 * root.s
        y: 14 * root.s
        width: root.width - 28 * root.s
        spacing: 12 * root.s

        Cap {
            width: parent.width
            text: (root.service ? root.service.deviceName : "Redmi Buds").toUpperCase()
            elide: Text.ElideRight
        }
        Rectangle { width: parent.width; height: 1; color: Theme.border }

        Text {
            visible: !root.ready
            width: parent.width
            wrapMode: Text.WordWrap
            text: !root.service || !root.service.linked ? "Not connected. Connect the buds in your Bluetooth settings."
                : (root.service.error !== "" ? root.service.error : "Connecting…")
            color: Theme.dim
            font.family: Theme.mono
            font.pixelSize: 11 * root.s
        }

        Row {
            id: batteries
            visible: root.ready
            width: parent.width
            Repeater {
                model: [
                    { label: "Left", b: root.info.left },
                    { label: "Right", b: root.info.right },
                    { label: "Case", b: root.info.case }
                ]
                delegate: Column {
                    id: cell
                    required property var modelData
                    readonly property int level: root.service ? root.service.level(modelData.b) : -1
                    width: batteries.width / 3
                    spacing: 5 * root.s
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: cell.modelData.label
                        color: Theme.dim
                        font.family: Theme.mono
                        font.pixelSize: 10 * root.s
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: cell.level < 0 ? "--" : cell.level + "%"
                        color: cell.level >= 0 && cell.level <= 20 ? Theme.sun : Theme.bright
                        font.family: Theme.mono
                        font.pixelSize: 15 * root.s
                    }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width * 0.7
                        height: 3 * root.s
                        color: Theme.hair
                        Rectangle {
                            width: parent.width * Math.max(0, cell.level) / 100
                            height: parent.height
                            color: cell.level <= 20 ? Theme.sun : Theme.accent
                        }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        opacity: cell.modelData.b && cell.modelData.b.charging ? 1 : 0
                        text: "charging"
                        color: Theme.dim
                        font.family: Theme.mono
                        font.pixelSize: 9 * root.s
                    }
                }
            }
        }

        Cap { visible: root.ready; text: "NOISE CONTROL" }
        Row {
            id: tiles
            visible: root.ready
            width: parent.width
            spacing: 6 * root.s
            Repeater {
                model: root.service ? root.service.modes : []
                delegate: Tile {
                    required property var modelData
                    width: (tiles.width - 2 * tiles.spacing) / 3
                    label: modelData.label
                    on: root.service.mode === modelData.name
                    onPicked: root.service.setMode(modelData)
                }
            }
        }
    }
}
