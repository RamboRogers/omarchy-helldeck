// SPDX-License-Identifier: Apache-2.0
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Ui
import qs.Commons as Commons

BarWidget {
    id: root
    moduleName: "io.github.ramborogers.helldeck"
    implicitWidth: button.implicitWidth
    implicitHeight: button.implicitHeight

    property bool opened: false
    property var snapshot: null
    property string problem: "Checking HellDeck…"
    property string message: ""
    readonly property string executable: Quickshell.env("HOME") + "/.local/bin/helldeck"
    readonly property bool online: snapshot?.running === true
    readonly property bool armed: online && snapshot.connected && snapshot.armed
    readonly property string indicator: !snapshot ? "—" : !online ? "Off"
            : !snapshot.connected ? "No deck" : !armed ? "Paused"
            : snapshot.focused ? "Live" : "Wait game"
    readonly property bool locked: bar?.sessionLocked === true
    readonly property int period: Math.max(1, Math.min(60, Number(setting("refreshSeconds", 3)) || 3))

    function close() {
        opened = false
        message = ""
    }

    function refresh() {
        if (!locked && !probe.running && !action.running)
            probe.running = true
    }

    function acceptStatus(code, output) {
        let data
        try { data = JSON.parse(output) } catch (e) { data = null }
        if (code !== 0 || typeof data?.running !== "boolean" || typeof data.connected !== "boolean"
            || typeof data.armed !== "boolean" || typeof data.focused !== "boolean"
            || !Array.isArray(data.loadout)) {
            snapshot = null
            problem = timedOut(code) ? "Status timed out. Tap Retry."
                    : code === 127 ? "Install HellDeck 0.2 or later in ~/.local/bin."
                                   : "Status unavailable. Check helldeck status --json."
            return
        }
        snapshot = data
        problem = ""
    }

    onLockedChanged: if (locked) close()
    onOpenedChanged: if (opened) refresh()

    Timer {
        running: !root.locked
        repeat: true
        triggeredOnStart: true
        interval: root.opened ? 1000 : !root.snapshot ? 30000 : root.period * 1000
        onTriggered: root.refresh()
    }

    // Keep paths and arguments out of the script. Bound both streams before
    // Quickshell buffers them, and time out the whole pipeline including head.
    function bounded(seconds, argv) {
        return ["/usr/bin/timeout", "--kill-after=1s", seconds + "s",
                "/usr/bin/bash", "--noprofile", "--norc", "-o", "pipefail",
                "-c", '"$@" 2>&1 | /usr/bin/head -c 8192', "helldeck"].concat(argv)
    }

    function timedOut(code) {
        return code === 124 || code === 137 || code === 9
    }

    Process {
        id: probe
        command: root.bounded(3, [root.executable, "status", "--json"])
        stdout: StdioCollector { id: statusOutput; waitForEnd: true }
        onExited: code => root.acceptStatus(code, statusOutput.text)
    }

    Process {
        id: action
        property bool diagnosing: false
        function perform(diagnostics) {
            if (running || root.locked || !root.snapshot || (diagnostics && root.online)) return
            diagnosing = diagnostics
            root.message = ""
            command = root.bounded(10, diagnostics ? [root.executable, "doctor"]
                    : root.online ? ["/usr/bin/systemctl", "--user", "stop", "helldeck.service"]
                    : [root.executable + "-launch"])
            running = true
        }
        stdout: StdioCollector { id: output; waitForEnd: true }
        onExited: code => {
            if (root.opened && (diagnosing || code !== 0))
                root.message = root.timedOut(code) ? "Command timed out. Check HellDeck status."
                        : output.text.trim().slice(0, 480)
                        || "Check the HellDeck user service log."
            root.refresh()
        }
    }

    BarIconButton {
        id: button
        anchors.fill: parent
        bar: root.bar
        text: "󰊴"
        labelText: !root.vertical && root.setting("showState", true) ? root.indicator : ""
        tooltipText: "HellDeck · " + (root.problem || root.indicator)
        active: root.armed
        onPressed: b => {
            if (b !== Qt.LeftButton || root.locked) return
            if (root.opened) root.close()
            else root.opened = true
        }
    }

    component Label: Text {
        font.family: Commons.Style.font.family
        font.pixelSize: Commons.Style.font.body
        color: Commons.Color.popups.text
        textFormat: Text.PlainText
    }

    PopupCard {
        id: popup
        owner: root
        anchorItem: button
        bar: root.bar
        open: root.opened
        contentWidth: fittedContentWidth(Commons.Style.space(350))
        contentHeight: fittedContentHeight(body.implicitHeight)

        Flickable {
            anchors.fill: parent
            clip: true
            contentWidth: width
            contentHeight: body.implicitHeight
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: body
                width: parent.width
                spacing: Commons.Style.space(10)

                RowLayout {
                    Layout.fillWidth: true
                    Label {
                        Layout.fillWidth: true
                        text: "HELLDECK"
                        font.pixelSize: Commons.Style.font.heading
                        font.letterSpacing: Commons.Style.space(2)
                        font.bold: true
                    }
                    Label {
                        text: "● " + root.indicator.toUpperCase()
                        color: root.armed ? Commons.Color.urgent : Commons.Color.accent
                        font.bold: true
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: Commons.Color.popups.text
                    opacity: 0.2
                }

                GridLayout {
                    visible: root.online
                    Layout.fillWidth: true
                    columns: 2
                    rowSpacing: Commons.Style.space(6)
                    Label { Layout.fillWidth: true; text: "Stream Deck MK.2"; opacity: 0.75 }
                    Label { Layout.alignment: Qt.AlignRight; text: root.snapshot?.connected ? "Connected" : "Disconnected" }
                    Label { Layout.fillWidth: true; text: "Helldivers 2"; opacity: 0.75 }
                    Label { Layout.alignment: Qt.AlignRight; text: root.snapshot?.focused ? "In focus" : "Out of focus" }
                    Label { Layout.fillWidth: true; text: "Input"; opacity: 0.75 }
                    Label { Layout.alignment: Qt.AlignRight; text: root.armed ? "Armed" : "Paused" }
                }

                ColumnLayout {
                    visible: root.online && root.setting("showLoadout", true)
                    Layout.fillWidth: true
                    spacing: Commons.Style.space(4)
                    Label {
                        text: "LOADOUT"
                        font.bold: true
                        font.pixelSize: Commons.Style.font.bodySmall
                        color: Commons.Color.accent
                    }
                    Repeater {
                        model: 4
                        RowLayout {
                            required property int index
                            Layout.fillWidth: true
                            Label {
                                text: "0" + (parent.index + 1)
                                color: Commons.Color.accent
                                font.bold: true
                            }
                            Label {
                                Layout.fillWidth: true
                                text: root.snapshot?.loadout[parent.index] || "—"
                                wrapMode: Text.Wrap
                            }
                        }
                    }
                }

                Label {
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    font.pixelSize: Commons.Style.font.bodySmall
                    opacity: 0.8
                    text: root.problem || (root.online
                          ? "Use Arm / Pause on the deck. Diagnostics require stopping HellDeck."
                          : "HellDeck starts paused. Use Arm on the deck to enable input.")
                }

                RowLayout {
                    Layout.fillWidth: true
                    Button {
                        Layout.fillWidth: true
                        bordered: true
                        enabled: !action.running
                        text: !root.snapshot ? "Retry" : root.online ? "Stop HellDeck" : "Start HellDeck"
                        onClicked: root.snapshot ? action.perform(false) : root.refresh()
                    }
                    Button {
                        Layout.fillWidth: true
                        visible: !!root.snapshot && !root.online
                        bordered: true
                        enabled: !action.running
                        text: "Diagnostics"
                        onClicked: action.perform(true)
                    }
                }

                Label {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: action.running ? "Working…" : root.message
                    wrapMode: Text.Wrap
                    font.pixelSize: Commons.Style.font.bodySmall
                }
            }
        }
    }
}
