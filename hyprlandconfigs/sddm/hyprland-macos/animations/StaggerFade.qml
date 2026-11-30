import QtQuick

Item {
    id: root

    property int delay: 0
    property int duration: 500
    property real startOffsetY: 14
    property real startScale: 0.985
    property bool active: false
    property bool reducedMotion: false

    default property alias content: container.data

    Item {
        id: container
        anchors.fill: parent
        opacity: root.reducedMotion ? 1.0 : 0.0
        scale: root.reducedMotion ? 1.0 : root.startScale
        transform: Translate {
            id: translateTransform
            y: root.reducedMotion ? 0 : root.startOffsetY
        }

        SequentialAnimation {
            id: entranceAnim
            running: root.active && !root.reducedMotion

            PauseAnimation {
                duration: root.delay
            }

            ParallelAnimation {
                NumberAnimation {
                    target: container
                    property: "opacity"
                    from: 0.0
                    to: 1.0
                    duration: root.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0]
                }
                NumberAnimation {
                    target: translateTransform
                    property: "y"
                    from: root.startOffsetY
                    to: 0
                    duration: root.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: [0.16, 1.0, 0.30, 1.0, 1.0, 1.0]
                }
                NumberAnimation {
                    target: container
                    property: "scale"
                    from: root.startScale
                    to: 1.0
                    duration: root.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: [0.16, 1.0, 0.30, 1.0, 1.0, 1.0]
                }
            }
        }
    }
}
