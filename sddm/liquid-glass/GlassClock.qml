import QtQuick

// Large time drawn as glass, refracting `backdrop` (a screen-sized texture).
Item {
    id: root
    required property var backdrop
    required property size screenSize
    property string text: ""
    property string family: "Geist"

    implicitWidth: label.implicitWidth + 40
    implicitHeight: label.implicitHeight

    Text {
        id: label
        anchors.centerIn: parent
        text: root.text
        color: "white"
        font.family: root.family
        font.weight: Font.DemiBold
        font.variableAxes: ({ "wght": 600 })
        renderType: Text.CurveRendering
        font.pixelSize: Math.round(root.screenSize.height * 0.17)
    }
    ShaderEffectSource { id: maskTex; visible: false; sourceItem: label; hideSource: true; smooth: true; textureSize: Qt.size(root.width * 2, root.height * 2); sourceRect: Qt.rect(-label.x, -label.y, root.width, root.height) }
    ShaderEffect {
        anchors.fill: parent
        fragmentShader: Qt.resolvedUrl("glassclock.frag.qsb")
        property var mask: maskTex
        property var src: root.backdrop
        property size itemSize: Qt.size(width, height)
        property point itemPos: Qt.point(root.x, root.y)
        property size screenSize: root.screenSize
        property real rim: Math.max(6, label.font.pixelSize * 0.05)
    }
}
