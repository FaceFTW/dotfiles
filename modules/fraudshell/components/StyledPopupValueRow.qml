// Modified from https://github.com/end-4/dots-hyprland/blob/main/dots/.config/quickshell/ii/modules/ii/bar/StyledPopupValueRow.qml

import QtQuick
import QtQuick.Layouts
import qs

RowLayout {
    id: root
    required property string icon
    required property string label
    required property string value
    spacing: 4

    Glyph {
        Layout.alignment: Qt.AlignVCenter
        visible: root.icon !== ""
        text: root.icon
        iconSize: Sizes.font.large
    }
    StyledText {
        Layout.alignment: Qt.AlignVCenter
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        text: root.label
        elide: Text.ElideRight
    }
    StyledText {
        Layout.alignment: Qt.AlignVCenter
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        horizontalAlignment: Text.AlignRight
        visible: root.value !== ""
        elide: Text.ElideLeft
        text: root.value
    }
}
