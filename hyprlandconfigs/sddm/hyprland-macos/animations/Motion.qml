import QtQuick

QtObject {
    id: motion

    property bool reducedMotion: (typeof config !== "undefined" && config.ReducedMotion === "true")

    // macOS-inspired Bezier curves (BezierSpline requires control points + end point [1.0, 1.0])
    readonly property var easeOutCurve: [0.22, 1.0, 0.36, 1.0, 1.0, 1.0]
    readonly property var easeInOutCurve: [0.40, 0.0, 0.20, 1.0, 1.0, 1.0]
    readonly property var springSoftCurve: [0.16, 1.0, 0.30, 1.0, 1.0, 1.0]

    // Durations (ms) - collapse to minimal values when reducedMotion is enabled
    readonly property int fast: reducedMotion ? 1 : 150
    readonly property int normal: reducedMotion ? 1 : 220
    readonly property int medium: reducedMotion ? 1 : 380
    readonly property int slow: reducedMotion ? 1 : 500

    // Stagger entrance timings (ms)
    readonly property int wallpaperDelay: 0
    readonly property int wallpaperDuration: reducedMotion ? 1 : 500

    readonly property int clockDelay: reducedMotion ? 0 : 150
    readonly property int clockDuration: reducedMotion ? 1 : 550

    readonly property int avatarDelay: reducedMotion ? 0 : 250
    readonly property int avatarDuration: reducedMotion ? 1 : 500

    readonly property int usernameDelay: reducedMotion ? 0 : 300
    readonly property int usernameDuration: reducedMotion ? 1 : 500

    readonly property int passwordDelay: reducedMotion ? 0 : 400
    readonly property int passwordDuration: reducedMotion ? 1 : 500

    readonly property int controlsDelay: reducedMotion ? 0 : 500
    readonly property int controlsDuration: reducedMotion ? 1 : 500
}
