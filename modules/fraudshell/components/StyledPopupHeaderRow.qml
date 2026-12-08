// Modified from https://github.com/end-4/dots-hyprland/blob/main/dots/.config/quickshell/ii/modules/ii/bar/StyledPopupHeaderRow.qml

import QtQuick
import qs

Row {
    id: root
    required property var icon
    required property var label
    spacing: 5

    Glyph {
        anchors.verticalCenter: parent.verticalCenter
        fill: 0
        text: root.icon
        iconSize: Sizes.font.larger
    }

    StyledText {
        text: root.label
        font.weight: Font.Bold
        font.pixelSize: Sizes.font.huge
        anchors.verticalCenter: parent.verticalCenter
    }
}
