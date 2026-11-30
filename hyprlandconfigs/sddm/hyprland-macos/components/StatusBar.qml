import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property var sessionModelRef: null
    property var sddmRef: null
    property var keyboardRef: null
    property int sessionIndex: 0
    property string fontFamily: "Adwaita Sans"
    property bool reducedMotion: false

    signal sessionSelected(int index)

    implicitHeight: 44

    function closePopups() {
        sessionSelector.closeMenu()
        powerControls.closeMenu()
    }

    function currentLayoutLabel() {
        if (!keyboardRef || !keyboardRef.layouts || keyboardRef.layouts.length === 0)
            return "English"
        var idx = keyboardRef.currentLayout
        if (idx < 0 || idx >= keyboardRef.layouts.length)
            idx = 0
        var layout = keyboardRef.layouts[idx]
        if (layout && layout.longName && layout.longName.length > 0)
            return layout.longName
        if (layout && layout.shortName && layout.shortName.length > 0)
            return layout.shortName.toUpperCase()
        return "US"
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 32
        anchors.rightMargin: 32

        // Left: Keyboard Layout Indicator
        Rectangle {
            Layout.alignment: Qt.AlignVCenter
            width: kbRow.implicitWidth + 24
            height: 34
            radius: 17
            color: kbMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.08)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.14)
            Behavior on color { ColorAnimation { duration: 150 } }

            RowLayout {
                id: kbRow
                anchors.centerIn: parent
                spacing: 7

                Text {
                    text: "⌨"
                    color: Qt.rgba(1, 1, 1, 0.72)
                    font.pixelSize: 13
                }

                Text {
                    text: root.currentLayoutLabel()
                    color: "#F1F5F9"
                    font.family: root.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.Medium
                }
            }

            MouseArea {
                id: kbMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (root.keyboardRef && root.keyboardRef.layouts && root.keyboardRef.layouts.length > 1) {
                        root.keyboardRef.currentLayout = (root.keyboardRef.currentLayout + 1) % root.keyboardRef.layouts.length
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }

        // Center: Session Selector
        SessionSelector {
            id: sessionSelector
            Layout.alignment: Qt.AlignVCenter
            sessionModelRef: root.sessionModelRef
            currentIndex: root.sessionIndex
            fontFamily: root.fontFamily
            reducedMotion: root.reducedMotion
            onMenuOpenChanged: {
                if (menuOpen)
                    powerControls.closeMenu()
            }
            onSessionSelected: function(idx) {
                root.sessionIndex = idx
                root.sessionSelected(idx)
            }
        }

        Item { Layout.fillWidth: true }

        // Right: Power Controls
        PowerControls {
            id: powerControls
            Layout.alignment: Qt.AlignVCenter
            sddmRef: root.sddmRef
            fontFamily: root.fontFamily
            reducedMotion: root.reducedMotion
            onMenuOpenChanged: {
                if (menuOpen)
                    sessionSelector.closeMenu()
            }
        }
    }
}
