pragma ComponentBehavior: Bound
import QtQuick
import Ryoku.PluginKit.Singletons

// The bar mark: a pair of earbuds in the accent colour, faded while the buds
// are away. The lower battery level can be shown beside it.
Item {
    id: root

    property var pluginApi
    property var screen
    property bool active: false
    property string density: "glyph"
    property real s: 1
    property real widthBudget: 0
    property bool open: false
    property real reveal: 0
    property bool tabActive: false
    signal requestClose()

    readonly property var service: pluginApi ? pluginApi.mainInstance : null
    readonly property var settings: pluginApi ? pluginApi.pluginSettings : null
    readonly property bool ready: service ? service.ready : false
    readonly property int battery: service ? service.battery : -1
    readonly property bool showBattery: settings ? (settings.showBattery ?? false) : false
    readonly property color ink: Theme.accent

    implicitWidth: row.implicitWidth
    implicitHeight: Math.max(row.implicitHeight, 18 * root.s)

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6 * root.s
        opacity: root.ready ? 1 : 0.4

        Item {
            anchors.verticalCenter: parent.verticalCenter
            width: 15 * root.s
            height: 14 * root.s
            Repeater {
                model: 2
                delegate: Item {
                    id: bud
                    required property int index
                    width: 6.5 * root.s
                    height: parent.height
                    x: index === 0 ? 0 : parent.width - width
                    Rectangle {
                        width: parent.width
                        height: width
                        radius: width / 2
                        color: root.ink
                    }
                    Rectangle {
                        x: bud.index === 0 ? parent.width - width : 0
                        y: parent.width / 2
                        width: 2.6 * root.s
                        height: parent.height - y
                        radius: width / 2
                        color: root.ink
                    }
                }
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.showBattery && root.battery >= 0
            text: root.battery + "%"
            color: root.battery >= 0 && root.battery <= 20 ? Theme.sun : root.ink
            font.family: Theme.mono
            font.pixelSize: 13 * root.s
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (!root.pluginApi)
                return;
            if (root.open)
                root.requestClose();
            else if (root.pluginApi.togglePanel)
                root.pluginApi.togglePanel();
        }
    }
}
