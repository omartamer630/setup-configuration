import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: root

    property string fontFamily: "Adwaita Sans"
    property bool use24Hour: true
    property bool showSeconds: false

    spacing: 4

    property string timeString: ""
    property string dateString: ""

    function updateClock() {
        var now = new Date()
        var timeFormat = root.use24Hour
                ? (root.showSeconds ? "HH:mm:ss" : "HH:mm")
                : (root.showSeconds ? "h:mm:ss ap" : "h:mm ap")
        root.timeString = Qt.formatDateTime(now, timeFormat)
        root.dateString = Qt.formatDateTime(now, "dddd, MMM d")
    }

    Component.onCompleted: updateClock()

    Timer {
        interval: root.showSeconds ? 1000 : 15000
        running: true
        repeat: true
        onTriggered: root.updateClock()
    }

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: root.timeString
        color: "#F5F7FA"
        font.family: root.fontFamily
        font.pixelSize: 84
        font.weight: Font.Light
        font.letterSpacing: -2.0
        renderType: Text.NativeRendering
    }

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: root.dateString
        color: Qt.rgba(0.96, 0.97, 0.98, 0.78)
        font.family: root.fontFamily
        font.pixelSize: 18
        font.weight: Font.Medium
        font.letterSpacing: 0.2
        renderType: Text.NativeRendering
    }
}
