import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtGraphicalEffects 1.15

Item {
    id: root
    width: 1920
    height: 1080

    // Background color (sampled from logo - black)
    Rectangle {
        anchors.fill: parent
        color: "#000000"
    }

    // Centered logo
    Image {
        id: logo
        source: "archmallow-logo.png"
        anchors.centerIn: parent
        fillMode: Image.PreserveAspectFit
        sourceSize.height: Math.min(parent.height * 0.6, 800)
        smooth: true
    }

    // Login form
    Column {
        id: loginForm
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 80
        spacing: 16
        width: 400

        // Username field
        TextField {
            id: usernameField
            width: parent.width
            placeholderText: qsTr("Username")
            font.pixelSize: 18
            padding: 12
            background: Rectangle {
                radius: 8
                color: "#1a1a1a"
                border.color: "#333333"
                border.width: 1
            }
            color: "#ffffff"
            selectionColor: "#1793D1"
            selectedTextColor: "#ffffff"
        }

        // Password field
        TextField {
            id: passwordField
            width: parent.width
            placeholderText: qsTr("Password")
            echoMode: TextField.Password
            font.pixelSize: 18
            padding: 12
            background: Rectangle {
                radius: 8
                color: "#1a1a1a"
                border.color: "#333333"
                border.width: 1
            }
            color: "#ffffff"
            selectionColor: "#1793D1"
            selectedTextColor: "#ffffff"
        }

        // Login button
        Button {
            id: loginButton
            width: parent.width
            height: 50
            text: qsTr("Login")
            font.pixelSize: 18
            font.bold: true
            background: Rectangle {
                radius: 8
                color: "#1793D1"
                border.color: "#1793D1"
                border.width: 0
            }
            color: "#ffffff"
            onClicked: {
                login(usernameField.text, passwordField.text)
            }
        }

        // Session selector
        ComboBox {
            id: sessionComboBox
            width: parent.width
            model: sessions
            textRole: "name"
            font.pixelSize: 16
            padding: 10
            background: Rectangle {
                radius: 8
                color: "#1a1a1a"
                border.color: "#333333"
                border.width: 1
            }
            delegate: ItemDelegate {
                width: parent.width
                text: model.name
                font.pixelSize: 16
                padding: 12
                highlighted: true
                contentItem: Text {
                    text: model.name
                    font.pixelSize: 16
                    color: "#ffffff"
                    elide: Text.ElideRight
                }
            }
            indicator: Canvas {
                width: 20
                height: 20
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.fillStyle = "#F4C2D7"
                    ctx.beginPath()
                    ctx.moveTo(10, 6)
                    ctx.lineTo(16, 12)
                    ctx.lineTo(4, 12)
                    ctx.closePath()
                    ctx.fill()
                }
            }
        }
    }

    // Clock
    Text {
        id: clock
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 40
        font.pixelSize: 48
        font.family: "JetBrains Mono"
        color: "#ffffff"
        text: Qt.formatTime(new Date(), "HH:mm")
        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: clock.text = Qt.formatTime(new Date(), "HH:mm")
        }
    }

    // Date
    Text {
        id: dateText
        anchors.top: clock.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: 4
        font.pixelSize: 16
        color: "#aaaaaa"
        text: Qt.formatDate(new Date(), "dddd, MMMM d, yyyy")
    }

    // Version info
    Text {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 20
        font.pixelSize: 12
        color: "#666666"
        text: "Archmallow Linux"
    }

    // Pink accent line at bottom
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 3
        color: "#F4C2D7"
    }
}