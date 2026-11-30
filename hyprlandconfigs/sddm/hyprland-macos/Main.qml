import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import SddmComponents 2.0
import "animations"
import "components"

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#090B10"

    // Safe config readers
    function cfg(key, fallback) {
        if (typeof config !== "undefined" && config[key] !== undefined && config[key] !== "")
            return config[key]
        return fallback
    }

    readonly property string fontFamily: String(cfg("FontFamily", "Adwaita Sans"))
    readonly property string wallpaperPath: String(cfg("Background", "assets/wallpaper.jpg"))
    readonly property bool blurEnabled: String(cfg("BackgroundBlur", "true")) === "true"
    readonly property real dimOpacity: Number(cfg("DimOpacity", "0.42"))
    readonly property bool parallaxEnabled: String(cfg("ParallaxEnabled", "true")) === "true"
    readonly property real parallaxStrength: Number(cfg("ParallaxStrength", "8"))
    readonly property bool use24Hour: String(cfg("Clock24Hour", "true")) === "true"
    readonly property bool showSeconds: String(cfg("ShowSeconds", "false")) === "true"

    property int selectedSessionIndex: 0
    property bool entranceStarted: false
    property bool authenticating: false
    property bool loginCompleted: false

    // Subtle mouse parallax state (-1..1 normalized)
    property real normMouseX: 0
    property real normMouseY: 0

    Motion {
        id: motion
    }

    function resolveInitialSession() {
        if (typeof sessionModel === "undefined" || !sessionModel || sessionModel.count === 0) {
            selectedSessionIndex = 0
            return
        }
        var preferred = String(cfg("DefaultSession", "hyprland")).toLowerCase()
        for (var i = 0; i < sessionModel.count; ++i) {
            var name = String(sessionModel.data(sessionModel.index(i, 0), Qt.UserRole + 2)).toLowerCase()
            var file = String(sessionModel.data(sessionModel.index(i, 0), Qt.UserRole + 1)).toLowerCase()
            if (name.indexOf(preferred) !== -1 || file.indexOf(preferred) !== -1) {
                selectedSessionIndex = i
                return
            }
        }
        selectedSessionIndex = sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    }

    Component.onCompleted: {
        resolveInitialSession()
        entranceStarted = true
        loginPanel.focusPassword()
    }

    Connections {
        target: typeof sddm !== "undefined" ? sddm : null

        function onLoginSucceeded() {
            root.authenticating = false
            root.loginCompleted = true
        }

        function onLoginFailed() {
            root.authenticating = false
            loginPanel.showError("Incorrect password")
        }
    }

    // Background + Parallax + Static Blur
    Item {
        id: wallpaperLayer
        anchors.fill: parent
        opacity: motion.reducedMotion ? 1.0 : (root.entranceStarted ? 1.0 : 0.0)
        scale: {
            if (motion.reducedMotion)
                return 1.0
            if (root.loginCompleted)
                return 1.028
            return root.entranceStarted ? 1.0 : 1.03
        }

        Behavior on opacity {
            NumberAnimation {
                duration: motion.wallpaperDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: motion.easeOutCurve
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: root.loginCompleted ? 260 : motion.wallpaperDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: motion.easeOutCurve
            }
        }

        Item {
            id: parallaxWrapper
            anchors.fill: parent
            anchors.margins: -20

            transform: Translate {
                x: (root.parallaxEnabled && !motion.reducedMotion) ? (-root.normMouseX * root.parallaxStrength) : 0
                y: (root.parallaxEnabled && !motion.reducedMotion) ? (-root.normMouseY * root.parallaxStrength) : 0

                Behavior on x {
                    NumberAnimation { duration: 450; easing.type: Easing.OutCubic }
                }
                Behavior on y {
                    NumberAnimation { duration: 450; easing.type: Easing.OutCubic }
                }
            }

            Image {
                id: bgImage
                anchors.fill: parent
                source: root.wallpaperPath
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                smooth: true
                visible: !root.blurEnabled
            }

            MultiEffect {
                anchors.fill: bgImage
                source: bgImage
                visible: root.blurEnabled
                blurEnabled: true
                blur: 0.42
                blurMax: 32
                autoPaddingEnabled: false
            }
        }

        // Restrained dark depth vignette
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(0.03, 0.04, 0.06, root.dimOpacity * 0.85) }
                GradientStop { position: 0.5; color: Qt.rgba(0.03, 0.04, 0.06, root.dimOpacity) }
                GradientStop { position: 1.0; color: Qt.rgba(0.02, 0.03, 0.05, Math.min(0.85, root.dimOpacity + 0.18)) }
            }
        }
    }

    // Subtle pointer tracking for parallax & popup dismissal
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPositionChanged: function(mouse) {
            if (root.width > 0 && root.height > 0) {
                root.normMouseX = (mouse.x / root.width) * 2.0 - 1.0
                root.normMouseY = (mouse.y / root.height) * 2.0 - 1.0
            }
        }
        onClicked: {
            statusBar.closePopups()
            loginPanel.focusPassword()
        }
    }

    // Foreground UI (fades/scales subtly on loginSucceeded)
    Item {
        id: foreground
        anchors.fill: parent
        opacity: root.loginCompleted ? 0.0 : 1.0
        scale: (root.loginCompleted && !motion.reducedMotion) ? 0.97 : 1.0

        Behavior on opacity {
            NumberAnimation {
                duration: motion.reducedMotion ? 1 : 220
                easing.type: Easing.BezierSpline
                easing.bezierCurve: motion.easeInOutCurve
            }
        }
        Behavior on scale {
            NumberAnimation {
                duration: motion.reducedMotion ? 1 : 220
                easing.type: Easing.BezierSpline
                easing.bezierCurve: motion.easeInOutCurve
            }
        }

        // Centered Clock + Login Stack
        ColumnLayout {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -24
            spacing: 42

            StaggerFade {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 420
                Layout.preferredHeight: 132
                active: root.entranceStarted
                delay: motion.clockDelay
                duration: motion.clockDuration
                startOffsetY: 16
                startScale: 0.98
                reducedMotion: motion.reducedMotion

                ClockDisplay {
                    anchors.centerIn: parent
                    fontFamily: root.fontFamily
                    use24Hour: root.use24Hour
                    showSeconds: root.showSeconds
                }
            }

            LoginPanel {
                id: loginPanel
                Layout.alignment: Qt.AlignHCenter
                userModelRef: typeof userModel !== "undefined" ? userModel : null
                initialUserIndex: (typeof userModel !== "undefined" && userModel && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
                fontFamily: root.fontFamily
                entranceActive: root.entranceStarted
                reducedMotion: motion.reducedMotion
                authenticating: root.authenticating
                capsLockOn: (typeof keyboard !== "undefined" && keyboard) ? keyboard.capsLock : false
                motion: motion

                onLoginRequested: function(userName, password) {
                    if (typeof sddm === "undefined" || !sddm)
                        return
                    root.authenticating = true
                    sddm.login(userName, password, root.selectedSessionIndex)
                }
            }
        }

        // Bottom Controls Bar
        StaggerFade {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 28
            height: 44
            active: root.entranceStarted
            delay: motion.controlsDelay
            duration: motion.controlsDuration
            startOffsetY: 10
            startScale: 0.99
            reducedMotion: motion.reducedMotion

            StatusBar {
                id: statusBar
                anchors.fill: parent
                sessionModelRef: typeof sessionModel !== "undefined" ? sessionModel : null
                sddmRef: typeof sddm !== "undefined" ? sddm : null
                keyboardRef: typeof keyboard !== "undefined" ? keyboard : null
                sessionIndex: root.selectedSessionIndex
                fontFamily: root.fontFamily
                reducedMotion: motion.reducedMotion

                onSessionSelected: function(idx) {
                    root.selectedSessionIndex = idx
                    loginPanel.focusPassword()
                }
            }
        }
    }
}
