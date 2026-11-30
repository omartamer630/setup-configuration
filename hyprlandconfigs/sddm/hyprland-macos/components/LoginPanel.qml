import QtQuick
import QtQuick.Layouts
import "../animations"

Item {
    id: root

    property var userModelRef: null
    property int initialUserIndex: 0
    property string fontFamily: "Adwaita Sans"
    property bool entranceActive: false
    property bool reducedMotion: false
    property bool authenticating: false
    property bool capsLockOn: false
    property var motion: null

    readonly property string selectedUserName: userSelector.currentUserName

    signal loginRequested(string userName, string password)

    implicitWidth: 320
    implicitHeight: 270

    function focusPassword() {
        passwordField.focusInput()
    }

    function showError(msg) {
        passwordField.triggerError(msg)
    }

    function clearError() {
        passwordField.clearError()
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 22

        StaggerFade {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 280
            Layout.preferredHeight: 148
            active: root.entranceActive
            delay: root.motion ? root.motion.avatarDelay : 250
            duration: root.motion ? root.motion.avatarDuration : 500
            startOffsetY: 16
            startScale: 0.94
            reducedMotion: root.reducedMotion

            UserSelector {
                id: userSelector
                anchors.fill: parent
                userModelRef: root.userModelRef
                currentIndex: root.initialUserIndex
                fontFamily: root.fontFamily
                reducedMotion: root.reducedMotion
                onUserChanged: {
                    passwordField.clearError()
                    passwordField.clearAndFocus()
                }
            }
        }

        StaggerFade {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 300
            Layout.preferredHeight: 92
            active: root.entranceActive
            delay: root.motion ? root.motion.passwordDelay : 400
            duration: root.motion ? root.motion.passwordDuration : 500
            startOffsetY: 14
            startScale: 0.98
            reducedMotion: root.reducedMotion

            PasswordField {
                id: passwordField
                anchors.fill: parent
                fontFamily: root.fontFamily
                authenticating: root.authenticating
                capsLockOn: root.capsLockOn
                reducedMotion: root.reducedMotion
                onSubmitted: function(pw) {
                    root.loginRequested(userSelector.currentUserName, pw)
                }
            }
        }
    }
}
