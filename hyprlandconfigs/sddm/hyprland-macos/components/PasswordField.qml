import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property string fontFamily: "Adwaita Sans"
    property bool authenticating: false
    property bool hasError: false
    property string errorText: ""
    property bool capsLockOn: false
    property bool reducedMotion: false

    signal submitted(string password)
    signal inputEdited()

    implicitWidth: 300
    implicitHeight: 92

    function clearAndFocus() {
        input.text = ""
        input.forceActiveFocus()
    }

    function focusInput() {
        input.forceActiveFocus()
    }

    function triggerError(msg) {
        hasError = true
        errorText = msg && msg.length > 0 ? msg : "Incorrect password"
        input.selectAll()
        input.forceActiveFocus()
        if (!reducedMotion) {
            errorGlide.restart()
        }
    }

    function clearError() {
        if (hasError) {
            hasError = false
            errorText = ""
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // Frosted glass password pill
        Rectangle {
            id: pill
            Layout.alignment: Qt.AlignHCenter
            width: 288
            height: 46
            radius: 23

            color: {
                if (root.hasError)
                    return Qt.rgba(0.24, 0.08, 0.10, 0.56)
                if (input.activeFocus)
                    return Qt.rgba(1.0, 1.0, 1.0, 0.16)
                return Qt.rgba(1.0, 1.0, 1.0, 0.11)
            }

            border.width: 1.2
            border.color: {
                if (root.hasError)
                    return Qt.rgba(0.97, 0.44, 0.44, 0.78)
                if (input.activeFocus)
                    return Qt.rgba(1.0, 1.0, 1.0, 0.40)
                return Qt.rgba(1.0, 1.0, 1.0, 0.18)
            }

            scale: (input.activeFocus && !root.reducedMotion) ? 1.012 : 1.0

            transform: Translate {
                id: errorOffset
                x: 0
            }

            Behavior on color {
                ColorAnimation { duration: 180; easing.type: Easing.OutCubic }
            }
            Behavior on border.color {
                ColorAnimation { duration: 180; easing.type: Easing.OutCubic }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0]
                }
            }

            // Subtle ~260ms damped horizontal glide on auth error
            SequentialAnimation {
                id: errorGlide
                NumberAnimation { target: errorOffset; property: "x"; to: -7; duration: 65; easing.type: Easing.OutCubic }
                NumberAnimation { target: errorOffset; property: "x"; to: 6;  duration: 75; easing.type: Easing.InOutCubic }
                NumberAnimation { target: errorOffset; property: "x"; to: -2; duration: 65; easing.type: Easing.InOutCubic }
                NumberAnimation { target: errorOffset; property: "x"; to: 0;  duration: 55; easing.type: Easing.OutCubic }
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 8
                spacing: 8

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        text: "Enter Password"
                        color: Qt.rgba(1, 1, 1, 0.44)
                        font.family: root.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.Normal
                        visible: input.text.length === 0
                        opacity: visible ? 1.0 : 0.0
                        Behavior on opacity { NumberAnimation { duration: 140 } }
                    }

                    TextInput {
                        id: input
                        anchors.fill: parent
                        verticalAlignment: TextInput.AlignVCenter
                        color: "#F8FAFC"
                        selectionColor: Qt.rgba(0.38, 0.65, 0.98, 0.45)
                        selectedTextColor: "#FFFFFF"
                        font.family: root.fontFamily
                        font.pixelSize: 15
                        font.letterSpacing: echoMode === TextInput.Password ? 2.5 : 0.2
                        echoMode: TextInput.Password
                        passwordCharacter: "•"
                        passwordMaskDelay: 0
                        clip: true
                        focus: true
                        enabled: !root.authenticating

                        onTextEdited: {
                            root.clearError()
                            root.inputEdited()
                        }

                        Keys.onReturnPressed: submitIfReady()
                        Keys.onEnterPressed: submitIfReady()

                        function submitIfReady() {
                            if (!root.authenticating) {
                                root.submitted(input.text)
                            }
                        }
                    }
                }

                // Caps Lock badge
                Rectangle {
                    visible: root.capsLockOn
                    width: 24
                    height: 24
                    radius: 12
                    color: Qt.rgba(1, 1, 1, 0.14)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.25)

                    Text {
                        anchors.centerIn: parent
                        text: "⇪"
                        color: "#F8FAFC"
                        font.pixelSize: 12
                    }
                }

                // Submit arrow button
                Rectangle {
                    id: submitBtn
                    width: 30
                    height: 30
                    radius: 15
                    color: {
                        if (submitMouse.pressed)
                            return Qt.rgba(1, 1, 1, 0.30)
                        if (submitMouse.containsMouse || input.text.length > 0)
                            return Qt.rgba(1, 1, 1, 0.20)
                        return Qt.rgba(1, 1, 1, 0.08)
                    }
                    scale: submitMouse.pressed ? 0.92 : (submitMouse.containsMouse ? 1.04 : 1.0)
                    opacity: root.authenticating ? 0.45 : 1.0

                    Behavior on color { ColorAnimation { duration: 140 } }
                    Behavior on scale {
                        NumberAnimation {
                            duration: 140
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0]
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: root.authenticating ? "…" : "→"
                        color: "#F8FAFC"
                        font.family: root.fontFamily
                        font.pixelSize: 15
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        id: submitMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        enabled: !root.authenticating
                        onClicked: root.submitted(input.text)
                    }
                }
            }
        }

        // Error message slot (reserved height prevents layout jump)
        Text {
            Layout.alignment: Qt.AlignHCenter
            height: 18
            text: root.hasError ? root.errorText : ""
            color: "#FCA5A5"
            font.family: root.fontFamily
            font.pixelSize: 13
            font.weight: Font.Medium
            opacity: root.hasError ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        }
    }
}
