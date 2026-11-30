import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property var sddmRef: null
    property string fontFamily: "Adwaita Sans"
    property bool reducedMotion: false
    property bool menuOpen: false

    implicitWidth: triggerBtn.width
    implicitHeight: triggerBtn.height

    function toggleMenu() {
        menuOpen = !menuOpen
    }

    function closeMenu() {
        menuOpen = false
    }

    // Power Pill Button
    Rectangle {
        id: triggerBtn
        width: triggerRow.implicitWidth + 24
        height: 34
        radius: 17
        color: root.menuOpen || triggerMouse.containsMouse
               ? Qt.rgba(1, 1, 1, 0.16)
               : Qt.rgba(1, 1, 1, 0.08)
        border.width: 1
        border.color: root.menuOpen
                      ? Qt.rgba(1, 1, 1, 0.30)
                      : Qt.rgba(1, 1, 1, 0.14)
        scale: triggerMouse.pressed ? 0.95 : (triggerMouse.containsMouse ? 1.02 : 1.0)

        Behavior on color { ColorAnimation { duration: 150 } }
        Behavior on border.color { ColorAnimation { duration: 150 } }
        Behavior on scale {
            NumberAnimation {
                duration: 140
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0]
            }
        }

        RowLayout {
            id: triggerRow
            anchors.centerIn: parent
            spacing: 7

            Text {
                text: "⏻"
                color: "#F1F5F9"
                font.pixelSize: 13
            }

            Text {
                text: "Power"
                color: "#F1F5F9"
                font.family: root.fontFamily
                font.pixelSize: 13
                font.weight: Font.Medium
            }
        }

        MouseArea {
            id: triggerMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.toggleMenu()
        }
    }

    // Power Popup Menu
    Rectangle {
        id: popup
        anchors.bottom: triggerBtn.top
        anchors.bottomMargin: 10
        anchors.right: triggerBtn.right
        width: 176
        height: menuCol.implicitHeight + 16
        radius: 14
        color: Qt.rgba(0.08, 0.09, 0.12, 0.86)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.18)

        transformOrigin: Item.BottomRight
        visible: opacity > 0.01
        opacity: root.menuOpen ? 1.0 : 0.0
        scale: root.menuOpen ? 1.0 : (root.reducedMotion ? 1.0 : 0.96)

        Behavior on opacity {
            NumberAnimation {
                duration: root.reducedMotion ? 1 : (root.menuOpen ? 170 : 130)
                easing.type: Easing.BezierSpline
                easing.bezierCurve: root.menuOpen
                                    ? [0.22, 1.0, 0.36, 1.0, 1.0, 1.0]
                                    : [0.40, 0.0, 0.20, 1.0, 1.0, 1.0]
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: root.reducedMotion ? 1 : (root.menuOpen ? 170 : 130)
                easing.type: Easing.BezierSpline
                easing.bezierCurve: root.menuOpen
                                    ? [0.22, 1.0, 0.36, 1.0, 1.0, 1.0]
                                    : [0.40, 0.0, 0.20, 1.0, 1.0, 1.0]
            }
        }

        ColumnLayout {
            id: menuCol
            anchors.fill: parent
            anchors.margins: 8
            spacing: 4

            Repeater {
                model: [
                    { label: "Sleep", icon: "☾", action: "suspend", accent: "#E2E8F0" },
                    { label: "Restart", icon: "↻", action: "reboot", accent: "#E2E8F0" },
                    { label: "Shut Down", icon: "⏻", action: "powerOff", accent: "#FCA5A5" }
                ]

                Rectangle {
                    id: actionRow
                    required property var modelData

                    Layout.fillWidth: true
                    height: 34
                    radius: 9
                    color: actionMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : "transparent"

                    Behavior on color { ColorAnimation { duration: 120 } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 10

                        Text {
                            text: actionRow.modelData.icon
                            color: actionRow.modelData.accent
                            font.pixelSize: 13
                            Layout.preferredWidth: 16
                        }

                        Text {
                            Layout.fillWidth: true
                            text: actionRow.modelData.label
                            color: actionRow.modelData.accent
                            font.family: root.fontFamily
                            font.pixelSize: 13
                            font.weight: Font.Medium
                        }
                    }

                    MouseArea {
                        id: actionMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            // Execute power action immediately without waiting for menu close animation
                            root.closeMenu()
                            if (!root.sddmRef)
                                return
                            if (actionRow.modelData.action === "suspend" && root.sddmRef.canSuspend)
                                root.sddmRef.suspend()
                            else if (actionRow.modelData.action === "reboot" && root.sddmRef.canReboot)
                                root.sddmRef.reboot()
                            else if (actionRow.modelData.action === "powerOff" && root.sddmRef.canPowerOff)
                                root.sddmRef.powerOff()
                        }
                    }
                }
            }
        }
    }
}
