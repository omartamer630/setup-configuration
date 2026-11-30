import QtQuick
import QtQuick.Layouts
import QtQuick.Effects

Item {
    id: root

    property var userModelRef: null
    property int currentIndex: 0
    property string fontFamily: "Adwaita Sans"
    property bool reducedMotion: false

    // Exposed user info
    property string currentUserName: ""
    property string currentDisplayName: ""
    property string currentIconPath: ""

    signal userChanged(int newIndex, string userName)

    implicitWidth: 280
    implicitHeight: 148

    function syncUser() {
        if (!userModelRef || userModelRef.count === 0) {
            currentUserName = "omartamer"
            currentDisplayName = "Omar"
            currentIconPath = "/var/lib/AccountsService/icons/omartamer"
            return
        }
        var idx = Math.max(0, Math.min(currentIndex, userModelRef.count - 1))
        var modelIdx = userModelRef.index(idx, 0)
        var name = userModelRef.data(modelIdx, Qt.UserRole + 1) // NameRole
        var realName = userModelRef.data(modelIdx, Qt.UserRole + 2) // RealNameRole
        var icon = userModelRef.data(modelIdx, Qt.UserRole + 4) // IconRole

        currentUserName = name ? String(name) : ""
        currentDisplayName = (realName && String(realName).length > 0) ? String(realName) : currentUserName
        currentIconPath = icon ? String(icon) : ""
    }

    function switchUser(delta) {
        if (!userModelRef || userModelRef.count <= 1)
            return
        var nextIdx = (currentIndex + delta + userModelRef.count) % userModelRef.count
        if (reducedMotion) {
            currentIndex = nextIdx
            syncUser()
            userChanged(currentIndex, currentUserName)
        } else {
            switchAnim.direction = delta >= 0 ? 1 : -1
            switchAnim.targetIndex = nextIdx
            switchAnim.restart()
        }
    }

    Component.onCompleted: syncUser()
    onCurrentIndexChanged: syncUser()

    SequentialAnimation {
        id: switchAnim
        property int direction: 1
        property int targetIndex: 0

        ParallelAnimation {
            NumberAnimation {
                target: userContainer
                property: "opacity"
                to: 0.0
                duration: 130
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.40, 0.0, 0.20, 1.0, 1.0, 1.0]
            }
            NumberAnimation {
                target: userSlide
                property: "x"
                to: -12 * switchAnim.direction
                duration: 130
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.40, 0.0, 0.20, 1.0, 1.0, 1.0]
            }
        }

        ScriptAction {
            script: {
                root.currentIndex = switchAnim.targetIndex
                root.syncUser()
                root.userChanged(root.currentIndex, root.currentUserName)
                userSlide.x = 12 * switchAnim.direction
                userContainer.scale = 0.96
            }
        }

        ParallelAnimation {
            NumberAnimation {
                target: userContainer
                property: "opacity"
                to: 1.0
                duration: 180
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0]
            }
            NumberAnimation {
                target: userSlide
                property: "x"
                to: 0
                duration: 180
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.16, 1.0, 0.30, 1.0, 1.0, 1.0]
            }
            NumberAnimation {
                target: userContainer
                property: "scale"
                to: 1.0
                duration: 180
                easing.type: Easing.BezierSpline
                easing.bezierCurve: [0.16, 1.0, 0.30, 1.0, 1.0, 1.0]
            }
        }
    }

    Item {
        id: userContainer
        anchors.fill: parent
        transform: Translate { id: userSlide; x: 0 }

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 14

            // Avatar + optional prev/next arrows
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 16

                // Previous user button (only when >1 user)
                Rectangle {
                    visible: userModelRef && userModelRef.count > 1
                    width: 28
                    height: 28
                    radius: 14
                    color: prevMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.06)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.12)
                    Behavior on color { ColorAnimation { duration: 140 } }

                    Text {
                        anchors.centerIn: parent
                        text: "‹"
                        color: Qt.rgba(1, 1, 1, 0.85)
                        font.pixelSize: 18
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        id: prevMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.switchUser(-1)
                    }
                }

                // Circular Avatar
                Item {
                    width: 92
                    height: 92

                    // Subtle glass ring
                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: Qt.rgba(1, 1, 1, 0.08)
                        border.width: 1.5
                        border.color: Qt.rgba(1, 1, 1, 0.24)
                    }

                    // Fallback monogram if image missing
                    Text {
                        anchors.centerIn: parent
                        visible: avatarImg.status !== Image.Ready
                        text: root.currentDisplayName.length > 0 ? root.currentDisplayName.charAt(0).toUpperCase() : "O"
                        color: "#F5F7FA"
                        font.family: root.fontFamily
                        font.pixelSize: 34
                        font.weight: Font.Medium
                    }

                    Image {
                        id: avatarImg
                        anchors.fill: parent
                        anchors.margins: 3
                        source: {
                            if (root.currentIconPath === "")
                                return ""
                            if (root.currentIconPath.indexOf("file:") === 0 || root.currentIconPath.indexOf("qrc:") === 0)
                                return root.currentIconPath
                            return "file://" + root.currentIconPath
                        }
                        fillMode: Image.PreserveAspectCrop
                        smooth: true
                        visible: false
                    }

                    Rectangle {
                        id: avatarMask
                        anchors.fill: avatarImg
                        radius: width / 2
                        visible: false
                        layer.enabled: true
                    }

                    MultiEffect {
                        anchors.fill: avatarImg
                        source: avatarImg
                        maskEnabled: true
                        maskSource: avatarMask
                        visible: avatarImg.status === Image.Ready
                    }
                }

                // Next user button (only when >1 user)
                Rectangle {
                    visible: userModelRef && userModelRef.count > 1
                    width: 28
                    height: 28
                    radius: 14
                    color: nextMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.06)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.12)
                    Behavior on color { ColorAnimation { duration: 140 } }

                    Text {
                        anchors.centerIn: parent
                        text: "›"
                        color: Qt.rgba(1, 1, 1, 0.85)
                        font.pixelSize: 18
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        id: nextMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.switchUser(1)
                    }
                }
            }

            // Username label
            Text {
                Layout.alignment: Qt.AlignHCenter
                text: root.currentDisplayName
                color: "#F5F7FA"
                font.family: root.fontFamily
                font.pixelSize: 21
                font.weight: Font.DemiBold
                font.letterSpacing: 0.2
                renderType: Text.NativeRendering
            }
        }
    }
}
