import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property var sessionModelRef: null
    property int currentIndex: 0
    property string fontFamily: "Adwaita Sans"
    property bool reducedMotion: false
    property bool menuOpen: false

    signal sessionSelected(int index)

    implicitWidth: triggerBtn.width
    implicitHeight: triggerBtn.height

    function sessionNameAt(idx) {
        if (!sessionModelRef || sessionModelRef.count === 0)
            return "Hyprland"
        var clamped = Math.max(0, Math.min(idx, sessionModelRef.count - 1))
        var name = sessionModelRef.data(sessionModelRef.index(clamped, 0), Qt.UserRole + 2)
        return name ? String(name) : "Session"
    }

    function toggleMenu() {
        menuOpen = !menuOpen
    }

    function closeMenu() {
        menuOpen = false
    }

    // Trigger Pill
    Rectangle {
        id: triggerBtn
        width: triggerRow.implicitWidth + 28
        height: 34
        radius: 17
        color: root.menuOpen || triggerMouse.containsMouse
               ? Qt.rgba(1, 1, 1, 0.16)
               : Qt.rgba(1, 1, 1, 0.08)
        border.width: 1
        border.color: root.menuOpen
                      ? Qt.rgba(1, 1, 1, 0.30)
                      : Qt.rgba(1, 1, 1, 0.14)
        scale: triggerMouse.pressed ? 0.96 : 1.0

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
            spacing: 8

            Rectangle {
                width: 7
                height: 7
                radius: 3.5
                color: "#7DD3FC"
            }

            Text {
                text: root.sessionNameAt(root.currentIndex)
                color: "#F1F5F9"
                font.family: root.fontFamily
                font.pixelSize: 13
                font.weight: Font.Medium
            }

            Text {
                text: root.menuOpen ? "▾" : "▴"
                color: Qt.rgba(1, 1, 1, 0.60)
                font.pixelSize: 11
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

    // Frosted Glass Popup Menu
    Rectangle {
        id: popup
        anchors.bottom: triggerBtn.top
        anchors.bottomMargin: 10
        anchors.horizontalCenter: triggerBtn.horizontalCenter
        width: Math.max(196, menuCol.implicitWidth + 16)
        height: menuCol.implicitHeight + 16
        radius: 14
        color: Qt.rgba(0.08, 0.09, 0.12, 0.84)
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.18)

        transformOrigin: Item.Bottom
        visible: opacity > 0.01
        opacity: root.menuOpen ? 1.0 : 0.0
        scale: root.menuOpen ? 1.0 : (root.reducedMotion ? 1.0 : 0.96)

        Behavior on opacity {
            NumberAnimation {
                duration: root.reducedMotion ? 1 : (root.menuOpen ? 180 : 140)
                easing.type: Easing.BezierSpline
                easing.bezierCurve: root.menuOpen
                                    ? [0.22, 1.0, 0.36, 1.0, 1.0, 1.0]
                                    : [0.40, 0.0, 0.20, 1.0, 1.0, 1.0]
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: root.reducedMotion ? 1 : (root.menuOpen ? 180 : 140)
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
                model: root.sessionModelRef ? root.sessionModelRef.count : 0

                Rectangle {
                    id: itemRow
                    required property int index
                    readonly property bool isSelected: index === root.currentIndex
                    readonly property string itemName: root.sessionNameAt(index)

                    Layout.fillWidth: true
                    height: 34
                    radius: 9
                    color: {
                        if (itemMouse.containsMouse)
                            return Qt.rgba(1, 1, 1, 0.14)
                        if (isSelected)
                            return Qt.rgba(1, 1, 1, 0.09)
                        return "transparent"
                    }

                    Behavior on color { ColorAnimation { duration: 120 } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 8

                        Text {
                            text: itemRow.isSelected ? "✓" : " "
                            color: "#7DD3FC"
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            Layout.preferredWidth: 14
                        }

                        Text {
                            Layout.fillWidth: true
                            text: itemRow.itemName
                            color: itemRow.isSelected ? "#FFFFFF" : Qt.rgba(1, 1, 1, 0.80)
                            font.family: root.fontFamily
                            font.pixelSize: 13
                            font.weight: itemRow.isSelected ? Font.DemiBold : Font.Normal
                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        id: itemMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.currentIndex = itemRow.index
                            root.sessionSelected(itemRow.index)
                            root.closeMenu()
                        }
                    }
                }
            }
        }
    }
}
