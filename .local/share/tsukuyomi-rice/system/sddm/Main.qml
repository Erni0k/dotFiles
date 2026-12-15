// tsukuyomi — ekran logowania SDDM (Qt 6)
import QtQuick

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#000000"

    readonly property real u: height / 1080
    readonly property color cWhite: "#e6e6e6"
    readonly property color cDim: "#6e6e6e"
    readonly property color cLine: "#2a2a2a"
    readonly property color cRed: "#d71921"
    readonly property string mono: "JetBrains Mono"

    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string sessionName: ""
    property bool busy: false
    property string status: ""
    property date now: new Date()

    readonly property var glyphs: ({
        "0": "01110100011001110101110011000101110",
        "1": "00100011000010000100001000010001110",
        "2": "01110100010000100010001000100011111",
        "3": "11111000100010000010000011000101110",
        "4": "00010001100101010010111110001000010",
        "5": "11111100001111000001000011000101110",
        "6": "00110010001000011110100011000101110",
        "7": "11111000010001000100010000100001000",
        "8": "01110100011000101110100011000101110",
        "9": "01110100011000101111000010001001100"
    })

    function pad(n) { return (n < 10 ? "0" : "") + n }
    function updateSession() {
        var it = sessions.itemAt(sessionIndex)
        sessionName = it ? it.sname : ""
    }
    function doLogin() {
        if (busy) return
        busy = true
        status = "authenticating"
        sddm.login(userField.text, pw.text, sessionIndex)
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false
            root.status = "access denied"
            pw.text = ""
            shake.restart()
            pw.forceActiveFocus()
        }
        function onLoginSucceeded() {
            root.status = "access granted"
        }
    }

    // modele SDDM czytane przez ukryte repeatery
    Item {
        visible: false
        Repeater {
            id: sessions
            model: sessionModel
            delegate: Item { property string sname: model.name }
            onItemAdded: root.updateSession()
        }
        Repeater {
            id: users
            model: userModel
            delegate: Item { property string uname: model.name }
            onItemAdded: function(index, item) {
                if (userField.text === "" && index === 0) userField.text = item.uname
            }
        }
    }

    Image {
        anchors.fill: parent
        source: "background.png"
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    component Glyph: Grid {
        property string bits: ""
        property color col: root.cWhite
        property real d: 14 * root.u
        columns: Math.round(bits.length / 7)
        spacing: Math.round(d * 0.45)
        Repeater {
            model: bits.length
            Rectangle {
                width: Math.round(d)
                height: width
                radius: width / 2
                color: bits.charAt(index) === "1" ? col : "#121212"
            }
        }
    }

    component Label: Text {
        color: root.cDim
        font.family: root.mono
        font.pixelSize: Math.round(15 * root.u)
        font.letterSpacing: Math.round(1.5 * root.u)
    }

    component Action: Label {
        property var act
        color: area.containsMouse ? root.cWhite : root.cDim
        MouseArea {
            id: area
            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.act()
        }
    }

    // narożniki
    Label {
        x: Math.round(56 * root.u)
        y: Math.round(48 * root.u)
        text: "[ SYS://" + sddm.hostName.toUpperCase() + " ]"
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: Math.round(56 * root.u)
        y: Math.round(48 * root.u)
        spacing: Math.round(10 * root.u)
        Rectangle {
            width: Math.round(9 * root.u)
            height: width
            radius: width / 2
            color: root.cRed
            anchors.verticalCenter: parent.verticalCenter
            SequentialAnimation on opacity {
                loops: Animation.Infinite
                NumberAnimation { to: 0.15; duration: 900 }
                NumberAnimation { to: 1; duration: 900 }
            }
        }
        Label { text: "AUTH REQUIRED" }
    }

    // zegar w kropkach
    Column {
        id: clockBox
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(root.height * 0.20)
        spacing: Math.round(28 * root.u)

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Math.round(22 * root.u)
            Glyph { bits: root.glyphs[root.pad(root.now.getHours()).charAt(0)] }
            Glyph { bits: root.glyphs[root.pad(root.now.getHours()).charAt(1)] }
            Glyph {
                bits: "0010100"
                col: root.cRed
                opacity: root.now.getSeconds() % 2 === 0 ? 1 : 0.25
            }
            Glyph { bits: root.glyphs[root.pad(root.now.getMinutes()).charAt(0)] }
            Glyph { bits: root.glyphs[root.pad(root.now.getMinutes()).charAt(1)] }
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(root.now, "dddd · dd.MM.yyyy").toUpperCase()
            font.letterSpacing: Math.round(5 * root.u)
        }
    }

    // formularz
    Column {
        id: form
        width: Math.round(440 * root.u)
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(root.height * 0.58)
        spacing: Math.round(18 * root.u)

        Row {
            spacing: Math.round(14 * root.u)
            leftPadding: Math.round(20 * root.u)
            Rectangle {
                width: Math.round(10 * root.u)
                height: width
                radius: width / 2
                color: root.cRed
                anchors.verticalCenter: parent.verticalCenter
            }
            TextInput {
                id: userField
                width: Math.round(380 * root.u)
                text: userModel.lastUser
                color: root.cWhite
                font.family: root.mono
                font.pixelSize: Math.round(19 * root.u)
                selectByMouse: true
                selectionColor: root.cRed
                KeyNavigation.tab: pw
                onAccepted: pw.forceActiveFocus()
                cursorDelegate: Rectangle {
                    width: Math.round(2 * root.u)
                    color: root.cRed
                    visible: userField.activeFocus
                }
            }
        }

        Item {
            id: pwBox
            width: parent.width
            height: Math.round(50 * root.u)
            transform: Translate { id: shakeT }

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: "#000000"
                border.width: Math.max(1, Math.round(root.u))
                border.color: pw.activeFocus ? root.cRed : root.cLine
                Behavior on border.color { ColorAnimation { duration: 200 } }
            }
            Text {
                id: arrow
                x: Math.round(20 * root.u)
                anchors.verticalCenter: parent.verticalCenter
                text: "▸"
                color: pw.activeFocus ? root.cWhite : root.cDim
                font.family: root.mono
                font.pixelSize: Math.round(18 * root.u)
            }
            TextInput {
                id: pw
                anchors.left: arrow.right
                anchors.leftMargin: Math.round(14 * root.u)
                anchors.right: parent.right
                anchors.rightMargin: Math.round(22 * root.u)
                anchors.verticalCenter: parent.verticalCenter
                echoMode: TextInput.Password
                passwordCharacter: "●"
                passwordMaskDelay: 0
                color: root.cWhite
                font.family: root.mono
                font.pixelSize: Math.round(16 * root.u)
                font.letterSpacing: Math.round(5 * root.u)
                clip: true
                focus: true
                enabled: !root.busy
                KeyNavigation.backtab: userField
                onTextEdited: if (root.status === "access denied") root.status = ""
                onAccepted: root.doLogin()
                cursorDelegate: Rectangle {
                    width: Math.round(9 * root.u)
                    color: root.cRed
                    visible: pw.activeFocus
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        NumberAnimation { to: 0; duration: 530 }
                        NumberAnimation { to: 1; duration: 530 }
                    }
                }
            }
            Label {
                anchors.left: pw.left
                anchors.verticalCenter: parent.verticalCenter
                visible: pw.text.length === 0
                text: "password"
                color: "#4a4a4a"
                font.pixelSize: Math.round(16 * root.u)
                leftPadding: pw.activeFocus ? Math.round(14 * root.u) : 0
            }
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            height: Math.round(20 * root.u)
            color: root.status === "access denied" ? root.cRed : (root.capsOn ? root.cRed : root.cDim)
            text: root.status !== "" ? root.status : (root.capsOn ? "caps lock" : "")
            font.pixelSize: Math.round(13 * root.u)
            font.letterSpacing: Math.round(3 * root.u)
        }
    }

    readonly property bool capsOn: typeof keyboard !== "undefined" && keyboard !== null && keyboard.capsLock

    SequentialAnimation {
        id: shake
        NumberAnimation { target: shakeT; property: "x"; to: -14 * root.u; duration: 50 }
        NumberAnimation { target: shakeT; property: "x"; to: 12 * root.u; duration: 70 }
        NumberAnimation { target: shakeT; property: "x"; to: -8 * root.u; duration: 70 }
        NumberAnimation { target: shakeT; property: "x"; to: 0; duration: 60 }
    }

    // dół
    Action {
        x: Math.round(56 * root.u)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(48 * root.u)
        text: "○ " + (root.sessionName !== "" ? root.sessionName.toLowerCase() : "session")
        act: function() {
            if (sessions.count > 0) {
                root.sessionIndex = (root.sessionIndex + 1) % sessions.count
                root.updateSession()
            }
        }
    }
    Label {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(48 * root.u)
        text: "trust no one. verify everything."
        color: "#4a4a4a"
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: Math.round(56 * root.u)
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.round(48 * root.u)
        spacing: Math.round(28 * root.u)
        Action { text: "[ suspend ]"; visible: sddm.canSuspend; act: function() { sddm.suspend() } }
        Action { text: "[ reboot ]"; visible: sddm.canReboot; act: function() { sddm.reboot() } }
        Action { text: "[ power off ]"; visible: sddm.canPowerOff; act: function() { sddm.powerOff() } }
    }

    Keys.onEscapePressed: root.status = ""
    Component.onCompleted: {
        if (userField.text === "") userField.forceActiveFocus()
        else pw.forceActiveFocus()
    }
}
