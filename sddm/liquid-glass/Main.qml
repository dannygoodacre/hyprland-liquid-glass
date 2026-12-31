import QtQuick
import QtQuick.Effects

Rectangle {
    id: surf
    width: 1920; height: 1080
    color: "#07070a"

    property int session: sessionModel.lastIndex
    property string error: ""
    // shortcut: always logs in the last user; add a user picker if this machine gets a second account.
    // lastUser is empty until SDDM has recorded a login, so fall back to the first account.
    readonly property string user: userModel.lastUser || (users.count > 0 && users.itemAt(0) ? users.itemAt(0).login : "")
    Repeater {
        id: users
        model: userModel
        delegate: Item { required property string name; readonly property string login: name }
    }

    function login() { error = ""; sddm.login(user, password.text, session) }
    Connections {
        target: sddm
        function onLoginFailed() { surf.error = "Wrong password"; password.text = ""; shake.restart() }
    }

    FontLoader { id: sf; source: "Geist-Variable.ttf" }
    Image { id: wall; anchors.fill: parent; source: "background.png"; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(width, height) }
    ShaderEffectSource { id: wallTex; visible: false; sourceItem: wall; live: true }

    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: surf.now = new Date() }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(surf.height * 0.08)
        text: Qt.formatDateTime(surf.now, "dddd d MMMM")
        color: "#f2f2f0"
        font { family: sf.name; pixelSize: Math.round(surf.height * 0.022); weight: Font.DemiBold; variableAxes: ({ "wght": 600 }) }
    }
    GlassClock {
        x: Math.round((surf.width - width) / 2)
        y: Math.round(surf.height * 0.11)
        backdrop: wallTex
        screenSize: Qt.size(surf.width, surf.height)
        family: sf.name
        text: Qt.formatDateTime(surf.now, "HH:mm")
    }

    Text {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: field.top; bottomMargin: 10 }
        text: surf.user
        color: "white"; style: Text.Raised; styleColor: "#80000000"
        font { family: sf.name; pixelSize: 15; weight: Font.DemiBold; variableAxes: ({ "wght": 600 }) }
    }

    component Frost: Item {
        id: frost
        property real radius: 17
        ShaderEffectSource {
            id: behind; anchors.fill: parent; visible: false; sourceItem: wall
            sourceRect: Qt.rect(frost.parent.x, frost.parent.y, frost.width, frost.height)
        }
        Rectangle { id: shape; anchors.fill: parent; radius: frost.radius; visible: false; layer.enabled: true }
        MultiEffect {
            anchors.fill: parent; source: behind
            blurEnabled: true; blur: 1.0; blurMax: 32; autoPaddingEnabled: false
            maskEnabled: true; maskSource: shape; maskThresholdMin: 0.5; maskSpreadAtMin: 1.0
        }
        Rectangle { anchors.fill: parent; radius: frost.radius; color: Qt.rgba(1, 1, 1, 0.22); border.color: Qt.rgba(1, 1, 1, 0.28) }
    }

    Item {
        id: field
        property real shakeX: 0
        width: 220; height: 34
        x: Math.round((surf.width - width) / 2)
        y: Math.round(surf.height * 0.92 - height)
        transform: Translate { x: field.shakeX }
        SequentialAnimation {
            id: shake
            NumberAnimation { target: field; property: "shakeX"; to: -14; duration: 50 }
            NumberAnimation { target: field; property: "shakeX"; to: 12; duration: 70 }
            NumberAnimation { target: field; property: "shakeX"; to: -8; duration: 70 }
            NumberAnimation { target: field; property: "shakeX"; to: 0; duration: 80 }
        }
        Frost { anchors.fill: parent }
        TextInput {
            id: password
            anchors { fill: parent; leftMargin: 14; rightMargin: 34 }
            verticalAlignment: TextInput.AlignVCenter
            clip: true; focus: true
            echoMode: TextInput.Password; passwordCharacter: "•"; passwordMaskDelay: 0
            color: "transparent"; selectionColor: "transparent"; selectedTextColor: "transparent"
            cursorDelegate: Item {}
            onAccepted: surf.login()
        }
        // Same dots as the lock screen (6px, 4px apart), drawn over the hidden text.
        Row {
            anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
            spacing: 4
            Repeater {
                model: Math.min(password.length, 16)
                Rectangle { width: 6; height: 6; radius: 3; color: "white" }
            }
        }
        Text {
            anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
            visible: password.text === ""
            text: "Enter Password"
            color: Qt.rgba(1, 1, 1, 0.75)
            font { family: sf.name; pixelSize: 13 }
        }
        Rectangle {
            anchors { right: parent.right; rightMargin: 5; verticalCenter: parent.verticalCenter }
            width: 24; height: 24; radius: 12
            color: Qt.rgba(1, 1, 1, 0.3)
            visible: password.text !== ""
            Text { anchors.centerIn: parent; text: "→"; color: "white"; font { family: sf.name; pixelSize: 15; weight: Font.DemiBold; variableAxes: ({ "wght": 600 }) } }
            TapHandler { onTapped: surf.login() }
        }
    }
    Text {
        anchors { horizontalCenter: parent.horizontalCenter; top: field.bottom; topMargin: 12 }
        text: surf.error
        color: "white"; style: Text.Raised; styleColor: "#80000000"
        font { family: sf.name; pixelSize: 13 }
    }

    // ── Session menu, top right ─────────────────────────────────────
    Item {
        id: picker
        property bool open: false
        readonly property string current: sessions.count > 0 && sessions.itemAt(surf.session) ? sessions.itemAt(surf.session).label : "Session"
        width: buttonText.implicitWidth + 28; height: 28
        anchors { top: parent.top; right: parent.right; margins: 12 }
        activeFocusOnTab: true
        Keys.onSpacePressed: open = !open
        Keys.onUpPressed: surf.session = Math.max(0, surf.session - 1)
        Keys.onDownPressed: surf.session = Math.min(sessions.count - 1, surf.session + 1)
        Accessible.role: Accessible.Button
        Accessible.name: "Desktop session: " + current
        Rectangle { anchors.fill: parent; radius: 14; color: Qt.rgba(1, 1, 1, picker.open || picker.activeFocus ? 0.28 : 0.16) }
        Text {
            id: buttonText
            anchors.centerIn: parent
            text: picker.current + "  ⌄"
            color: "white"; font { family: sf.name; pixelSize: 13; weight: Font.Medium; variableAxes: ({ "wght": 500 }) }
        }
        TapHandler { onTapped: picker.open = !picker.open }
    }
    Rectangle {
        anchors { top: picker.bottom; topMargin: 6; right: picker.right }
        width: 260; height: list.implicitHeight + 10
        radius: 12
        color: Qt.rgba(0.14, 0.14, 0.17, 0.85)
        border.color: Qt.rgba(1, 1, 1, 0.18)
        visible: picker.open
        Column {
            id: list
            x: 5; y: 5; width: parent.width - 10
            Repeater {
                id: sessions
                model: sessionModel
                delegate: Rectangle {
                    required property int index
                    required property string name
                    readonly property string label: name
                    width: list.width; height: 26; radius: 7
                    color: hover.hovered ? "#0a84ff" : "transparent"
                    Text {
                        anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                        text: (parent.index === surf.session ? "✓  " : "     ") + parent.name
                        color: "white"; font { family: sf.name; pixelSize: 13 }
                    }
                    HoverHandler { id: hover }
                    TapHandler { onTapped: { surf.session = parent.index; picker.open = false; password.forceActiveFocus() } }
                }
            }
        }
    }
    Component.onCompleted: password.forceActiveFocus()
}
