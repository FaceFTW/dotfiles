import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Button {
    id: root
    property alias rootContentItem: root.contentItem
    signal onClicked()

    Layout.fillWidth: true
    Layout.minimumHeight: 24
    Layout.preferredHeight: 32
    Layout.maximumHeight: 32
    implicitHeight: 32
    padding: 0
    leftPadding: 6
    rightPadding: 6
    onClicked: root.onClicked()

    background: Rectangle {
        radius: 4
        border.color: "#FFFFFF"
        border.width: 2
        gradient: Gradient {
            GradientStop {
                position: 0
                color: "#666666"
            }
            GradientStop {
                position: 0.5
                color: "#292929"
            }
            GradientStop {
                position: 1
                color: "#080808"
            }
        }
    }
}
