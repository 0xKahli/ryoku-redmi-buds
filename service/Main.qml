pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io

// State and commands for Redmi Buds, through the `redmibuds` program.
// BlueZ says when the buds connect, so nothing is polled while they are away.
Item {
    id: svc

    property var pluginApi

    readonly property var modes: [
        { name: "Off", arg: "off", label: "Off" },
        { name: "Noise cancelling", arg: "noise", label: "ANC" },
        { name: "Transparency", arg: "transparency", label: "Transparency" }
    ]

    readonly property bool linked: {
        var all = Bluetooth.devices ? Bluetooth.devices.values : [];
        for (var i = 0; i < all.length; i++) {
            var d = all[i];
            if (d && d.connected && ("" + (d.name || d.deviceName)).toLowerCase().indexOf("redmi buds") >= 0)
                return true;
        }
        return false;
    }

    property var info: ({})
    property string error: ""
    property string pending: ""     // mode shown while its command runs
    property string queued: ""      // last click made while a command was running

    readonly property bool ready: linked && info.connected === true
    readonly property string mode: !ready ? "" : (pending !== "" ? pending : (info.anc || ""))
    readonly property string deviceName: info.name || "Redmi Buds"
    // the bud that runs out first; -1 when unknown
    readonly property int battery: {
        if (!ready)
            return -1;
        var l = level(info.left), r = level(info.right);
        return l < 0 ? r : (r < 0 ? l : Math.min(l, r));
    }

    function level(b) {
        return b && typeof b.level === "number" ? b.level : -1;
    }

    function refresh() {
        if (linked && !statusProc.running && !setProc.running)
            statusProc.running = true;
    }

    function setMode(m) {
        if (!ready || m.name === mode)
            return;
        pending = m.name;
        if (setProc.running) {
            queued = m.arg;
            return;
        }
        statusProc.running = false; // the buds accept one connection at a time
        setProc.command = ["redmibuds", "anc", m.arg];
        setProc.running = true;
    }

    onLinkedChanged: {
        if (linked) {
            settle.interval = 3000; // give the buds a moment after connecting
            settle.restart();
        } else {
            info = ({});
            pending = "";
            error = "";
        }
    }

    Process {
        id: statusProc
        command: ["redmibuds", "status", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (setProc.running || !svc.linked || this.text.trim() === "")
                    return;
                try {
                    var d = JSON.parse(this.text);
                    svc.info = d;
                    svc.error = d.connected ? "" : (d.status || "");
                } catch (e) {
                    svc.error = "Unexpected answer from redmibuds";
                }
                svc.pending = "";
            }
        }
    }

    Process {
        id: setProc
        onExited: {
            if (svc.queued !== "") {
                var next = svc.queued;
                svc.queued = "";
                setProc.command = ["redmibuds", "anc", next];
                Qt.callLater(() => setProc.running = true);
            } else {
                settle.interval = 500; // then read the real mode back
                settle.restart();
            }
        }
    }

    Timer {
        id: settle
        interval: 500
        onTriggered: svc.refresh()
    }

    Timer {
        interval: svc.ready ? 60000 : 15000
        running: svc.linked
        repeat: true
        triggeredOnStart: true
        onTriggered: svc.refresh()
    }
}
