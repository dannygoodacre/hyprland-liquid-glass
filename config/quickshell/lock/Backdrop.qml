import QtQuick
import Quickshell.Io

// The current wallpaper of one screen (asked from awww), drawn sharp.
// Retries a few times, since at
// login awww may not be answering yet; until then it's plain near-black.
Item {
    id: root

    property string screenName: ""
    property string wallpaper: ""
    property int tries: 0

    Process {
        id: query
        running: true
        command: ["awww", "query"]
        stdout: StdioCollector {
            onStreamFinished: {
                let any = ""
                for (const l of text.split("\n")) {
                    const m = l.match(/^:?\s*([^:]+):.*image:\s*(.+)$/)
                    if (!m) continue
                    if (!any) any = m[2].trim()
                    if (m[1].trim() === root.screenName) { root.wallpaper = m[2].trim(); return }
                }
                root.wallpaper = any
                if (any === "" && root.tries < 6) retry.start()
            }
        }
    }
    Timer {
        id: retry
        interval: 500
        onTriggered: { root.tries++; query.running = true }
    }

    Rectangle { anchors.fill: parent; color: "#07070a" }
    Image {
        id: wall
        anchors.fill: parent
        source: root.wallpaper !== "" ? "file://" + root.wallpaper : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize: Qt.size(root.width, root.height)
    }
}
