import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import Quickshell
import Quickshell.Services.UPower
import Qt5Compat.GraphicalEffects
import "../components"
import "../themes"

// One screen of the lock, layout A ("Signature"): the wallpaper blurred
// behind the date and a large glass time at the top, and the password field as the dock capsule, where the
// dock sits.
Item {
    id: surf

    required property var lockRoot     // Lock.qml: password, errorText, busy, submit()
    property string screenName: ""

    readonly property color ink: "#ededea"
    readonly property color dim: "#9a9a94"

    Backdrop {
        id: backdrop
        anchors.fill: parent
        screenName: surf.screenName
        soft: false
    }
    // The backdrop as a texture, for the password capsule's refraction.
    ShaderEffectSource {
        id: backdropTex
        visible: false
        sourceItem: backdrop
        live: true
        hideSource: false
    }

    // ── Keyboard ─────────────────────────────────────────────────────
    // Plain key handling rather than a hidden text field: every screen
    // shares one password buffer (lockRoot.password).
    Item {
        id: keys
        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onPressed: e => {
            const r = surf.lockRoot
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) r.submit()
            else if (e.key === Qt.Key_Escape) r.password = ""
            else if (e.key === Qt.Key_Backspace)
                r.password = (e.modifiers & Qt.ControlModifier) ? "" : r.password.slice(0, -1)
            else if ((e.modifiers & Qt.ControlModifier) && e.key === Qt.Key_U) r.password = ""
            else if (e.text.length > 0 && !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
                     && e.text.charCodeAt(0) >= 32) {
                if (!r.busy) { r.password += e.text; r.errorText = "" }
            } else return
            e.accepted = true
        }
    }

    // ── Date and glass time, as on the macOS lock screen ─────────────
    SystemClock { id: clock; precision: SystemClock.Minutes }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(surf.height * 0.08)
        text: {
            let t = Qt.formatDateTime(clock.date, "dddd d MMMM")
            const bat = UPower.displayDevice
            if (bat && bat.isLaptopBattery) t += "  ·  " + Math.round(bat.percentage * 100) + "%"
            return t
        }
        color: "#f2f2f0"
        font.family: "Geist"
        font.pixelSize: Math.round(surf.height * 0.022)
        font.weight: Font.DemiBold
    }
    GlassClock {
        x: Math.round((surf.width - width) / 2)
        y: Math.round(surf.height * 0.11)
        backdrop: backdropTex
        screenSize: Qt.size(surf.width, surf.height)
        text: Qt.formatDateTime(clock.date, "HH:mm")
    }

    // ── Error line ───────────────────────────────────────────────────
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: cap.bottom
        anchors.topMargin: 12
        text: surf.lockRoot.errorText
        color: "#ffffff"; style: Text.Raised; styleColor: "#80000000"
        font.family: Material3.fontFamily
        font.pixelSize: 13
        opacity: text !== "" ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    // ── User ─────────────────────────────────────────────────────────
    Text {
        id: userName
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: cap.top
        anchors.bottomMargin: 10
        text: Quickshell.env("USER")
        color: "white"; style: Text.Raised; styleColor: "#80000000"
        font.family: "Geist"; font.pixelSize: 15; font.weight: Font.DemiBold
    }
    // ── Password capsule ─────────────────────────────────────────────
    Item {
        id: cap
        readonly property int count: surf.lockRoot.password.length
        width: 220
        height: 34
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(surf.height * 0.08)

        property real shake: 0
        transform: Translate { x: cap.shake }
        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: cap; property: "shake"; to: -14; duration: 50 }
            NumberAnimation { target: cap; property: "shake"; to: 12; duration: 70 }
            NumberAnimation { target: cap; property: "shake"; to: -8; duration: 70 }
            NumberAnimation { target: cap; property: "shake"; to: 5; duration: 70 }
            NumberAnimation { target: cap; property: "shake"; to: 0; duration: 80 }
        }
        Connections {
            target: surf.lockRoot
            function onFailed() { shakeAnim.restart() }
        }

        RectangularGlow {
            x: parent.width * 0.08
            y: parent.height * 0.45
            width: parent.width * 0.84
            height: parent.height * 0.5
            cornerRadius: height / 2
            glowRadius: 12
            spread: 0
            color: Qt.rgba(0, 0, 0, 0.18)
        }

        Rectangle {
            id: glass
            anchors.fill: parent
            radius: height / 2
            color: "transparent"
            border.color: Qt.rgba(1, 1, 1, 0.28)
            // Frosted: a blurred copy of the wallpaper behind the field, clipped to its shape.
            ClippingRectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: height / 2
                color: "transparent"
                ShaderEffectSource {
                    id: behind
                    visible: false
                    anchors.fill: parent
                    sourceItem: backdrop
                    sourceRect: Qt.rect(cap.x + cap.shake, cap.y, cap.width, cap.height)
                }
                MultiEffect { anchors.fill: parent; source: behind; blurEnabled: true; blur: 1.0; blurMax: 32 }
                Rectangle { anchors.fill: parent; color: Qt.rgba(1, 1, 1, 0.22) }
            }
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            visible: cap.count === 0
            text: "Enter Password"
            color: Qt.rgba(1, 1, 1, 0.75)
            font.family: "Geist"
            font.pixelSize: 13
        }

        Row {
            id: dots
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            opacity: surf.lockRoot.busy ? pulse.value : 1
            Repeater {
                model: Math.min(cap.count, 16)
                Rectangle {
                    width: 6
                    height: 6
                    radius: 3
                    color: "white"
                }
            }
        }
        QtObject {
            id: pulse
            property real value: 1
            property SequentialAnimation anim: SequentialAnimation {
                running: surf.lockRoot.busy
                loops: Animation.Infinite
                NumberAnimation { target: pulse; property: "value"; to: 0.3; duration: 450; easing.type: Easing.InOutSine }
                NumberAnimation { target: pulse; property: "value"; to: 1; duration: 450; easing.type: Easing.InOutSine }
                onStopped: pulse.value = 1
            }
        }

        Rectangle {
            anchors.right: parent.right
            anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            width: 24; height: 24; radius: 12
            color: Qt.rgba(1, 1, 1, 0.3)
            opacity: cap.count > 0 && !surf.lockRoot.busy ? 1 : 0
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 150 } }
            Text { anchors.centerIn: parent; text: "→"; color: "white"; font.family: "Geist"; font.pixelSize: 15; font.weight: Font.DemiBold }
            TapHandler { onTapped: surf.lockRoot.submit() }
        }
    }
}
