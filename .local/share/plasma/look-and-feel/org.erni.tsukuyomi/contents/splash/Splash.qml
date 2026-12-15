// tsukuyomi — ekran ładowania Plasmy (KSplash)
import QtQuick

Rectangle {
    id: root
    color: "#000000"
    property int stage

    onStageChanged: {
        if (stage >= 2 && content.opacity === 0 && !intro.running) intro.start()
    }

    Item {
        id: content
        anchors.centerIn: parent
        width: moon.width
        height: moon.height + title.anchors.topMargin + title.height + dots.anchors.topMargin + dots.height
        opacity: 0

        Image {
            id: moon
            source: "images/moon.png"
            width: Math.round(root.height * 0.30)
            height: width
            smooth: true
            anchors.horizontalCenter: parent.horizontalCenter
        }
        Image {
            id: title
            source: "images/title.png"
            width: Math.round(moon.width * 0.72)
            height: Math.round(width * 80 / 560)
            smooth: true
            anchors.top: moon.bottom
            anchors.topMargin: Math.round(root.height * 0.04)
            anchors.horizontalCenter: parent.horizontalCenter
        }
        Row {
            id: dots
            anchors.top: title.bottom
            anchors.topMargin: Math.round(root.height * 0.05)
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Math.round(root.height * 0.014)
            Repeater {
                model: 6
                Rectangle {
                    width: Math.round(root.height * 0.008)
                    height: width
                    radius: width / 2
                    color: index < root.stage ? (index === 5 ? "#d71921" : "#e6e6e6") : "#262626"
                    Behavior on color { ColorAnimation { duration: 250 } }
                }
            }
        }
    }

    Text {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(root.height * 0.05)
        anchors.horizontalCenter: parent.horizontalCenter
        text: "loading session"
        color: "#5c5c5c"
        font.family: "JetBrains Mono"
        font.pixelSize: Math.max(11, Math.round(root.height * 0.013))
        font.letterSpacing: 3
        opacity: content.opacity
    }

    NumberAnimation {
        id: intro
        target: content
        property: "opacity"
        from: 0
        to: 1
        duration: 700
        easing.type: Easing.InOutQuad
    }
}
