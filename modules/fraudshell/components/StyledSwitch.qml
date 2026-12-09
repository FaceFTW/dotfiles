import QtQuick
import QtQuick.Controls

Switch {
    id: root

    indicator: Item {
        implicitWidth: 48
        implicitHeight: 24
        opacity: 1

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: root.palette.mid
            border.color: root.checked ? "#1d1d1d" :"#FFFFFF"
            border.width: 1

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: parent.radius - 1
                visible: root.checked
                gradient: RainbowGradient {}
            }
        }

        Rectangle {
            x: root.checked ? parent.width - width - 2 : 2
            anchors.verticalCenter: parent.verticalCenter
            width: 20
            height: 20
            radius: height / 2
            color: "#FFFFFF"
            border.color: root.palette.dark
            border.width: 1
        }
    }
}
