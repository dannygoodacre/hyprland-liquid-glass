import QtQuick
import Quickshell

// The lock screen arriving as on macOS: it fades in over the desktop and
// settles from a slight zoom. The desktop is a snapshot that scripts/lock.sh
// takes just before locking, since a session lock hides the real one.
// Without a snapshot the lock screen just appears.
Item {
    id: root

    required property var lockRoot
    property string screenName: ""

    Image {
        id: desktop
        anchors.fill: parent
        cache: false
        source: screenName !== "" ? "file://" + Quickshell.env("XDG_RUNTIME_DIR") + "/lock-snap-" + screenName + ".ppm" : ""
        visible: ui.t < 1
    }

    LockSurface {
        id: ui
        anchors.fill: parent
        lockRoot: root.lockRoot
        screenName: root.screenName

        property real t: desktop.status === Image.Ready ? 0 : 1
        opacity: t
        scale: 1.08 - 0.08 * t
    }

    // The short pause lets the surface reach the screen before the motion starts.
    SequentialAnimation {
        running: desktop.status === Image.Ready
        PauseAnimation { duration: 80 }
        NumberAnimation { target: ui; property: "t"; from: 0; to: 1; duration: 500; easing.type: Easing.OutCubic }
    }
}
