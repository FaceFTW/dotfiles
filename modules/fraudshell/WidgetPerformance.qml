pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs
import qs.components
import qs.services

StyledWidget {
    id: root

    barContent: RowLayout {
        id: widgetRoot
        anchors.verticalCenter: parent.verticalCenter

        Row {
            spacing: 8
            RowLayout {
                id: cpu
                Row {
                    spacing: 4
                    Glyph {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "cpu"
                        iconSize: Sizes.widgetGlyphSize
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: (Performance.cpuUsage * 100).toFixed(0).toString() + "%"
                        font.pixelSize: Sizes.font.larger
                    }
                }
            }

            RowLayout {
                id: mem
                Row {
                    spacing: 4
                    Glyph {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "memory-stick"
                        iconSize: Sizes.widgetGlyphSize
                    }

                    StyledText {
                        anchors.verticalCenter: parent.verticalCenter
                        text: (Performance.memoryUsedPercentage * 100).toFixed(0).toString() + "%"
                        font.pixelSize: Sizes.font.larger
                    }
                }
            }
        }
    }
}
