pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs
import qs.components
import qs.services

StyledWidget {
    id: root

    property string networkName: Network.networkName
    property int networkStrength: Network.networkStrength
    property string wifiStatus: Network.wifiStatus
    property bool wifiEnabled: Network.wifiEnabled
    property bool ethernet: Network.ethernet

    function networkIcon() {
        if (ethernet)
            return "ethernet-port";
        if (!wifiEnabled)
            return "wifi-off";
        if (wifiStatus === "disconnected")
            return "wifi-off";
        if (wifiStatus === "connecting")
            return "wifi-sync";
        if (wifiStatus === "connected" && Network.active) {
            const strength = Network.active.strength ?? 0;
            if (strength > 75)
                return "wifi";
            if (strength > 50)
                return "wifi-high";
            if (strength > 25)
                return "wifi-low";
            return "wifi-zero";
        }
        return "globe-x";
    }

    function formatStrengthLabel(strength) {
        if (strength >= 80)
            return "Excellent";
        if (strength >= 60)
            return "Good";
        if (strength >= 40)
            return "Fair";
        if (strength >= 20)
            return "Poor";
        return "Very Poor";
    }

    barContent: Glyph {
        id: widgetRoot
        anchors.verticalCenter: parent.verticalCenter
        text: root.networkIcon()
        iconSize: Sizes.widgetGlyphSize
    }

    clickContent: ColumnLayout {
        spacing: 6
        implicitWidth: 540

        StyledPopupHeaderRow {
            icon: "network"
            label: "Wi-Fi Networks"
        }

        Repeater {
            model: Network.friendlyWifiNetworks

            delegate: ColumnLayout {
                id: networkEntry
                required property var modelData
                property bool expanded: false
                Layout.fillWidth: true
                spacing: 4

                StyledButton {
                    onClicked: networkEntry.expanded = !networkEntry.expanded
                    rootContentItem: RowLayout {
                        spacing: 8

                        Glyph {
                            Layout.alignment: Qt.AlignVCenter
                            text: {
                                const strength = networkEntry.modelData.strength ?? 0;
                                if (strength > 75)
                                    return "wifi";
                                if (strength > 50)
                                    return "wifi-high";
                                if (strength > 25)
                                    return "wifi-low";
                                return "wifi-zero";
                            }
                        }

                        StyledText {
                            text: networkEntry.modelData.ssid
                            font.pixelSize: Sizes.font.normal
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Glyph {
                            Layout.alignment: Qt.AlignVCenter
                            visible: networkEntry.modelData.active
                            text: "check"
                        }
                    }
                }

                // On-click content - What do we show
                Rectangle {
                    visible: networkEntry.expanded
                    Layout.fillWidth: true
                    implicitHeight: placeholderContent.implicitHeight + 16
                    color: "#000000"
                    border.color: "#FFFFFF"
                    border.width: 1

                    ColumnLayout {
                        id: placeholderContent
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 6

                        StyledText {
                            text: "Options"
                            font.pixelSize: Sizes.font.normal
                        }

                        StyledButton {
                            rootContentItem: RowLayout {
                                Glyph {
                                    iconSize: 24
                                    text: "plug"
                                }

                                Text {

                                }
                            }
                        }
                    }
                }
            }
        }

        StyledText {
            visible: Network.friendlyWifiNetworks.length === 0
            text: Network.wifiEnabled ? "No networks found" : "Enable Wi-Fi to scan"
            font.pixelSize: Sizes.font.large
        }
    }

    hoverContent: ColumnLayout {
        id: popupLayout
        anchors.centerIn: parent
        spacing: 4

        StyledPopupHeaderRow {
            icon: "network"
            label: "Network"
        }

        StyledPopupValueRow {
            icon: root.ethernet ? "ethernet-port" : "wifi"
            label: "Connection Type:"
            value: root.ethernet ? "Ethernet" : "Wi-Fi"
        }

        StyledPopupValueRow {
            visible: root.networkName
            icon: "title"
            label: "Connection Name:"
            value: root.networkName
        }

        StyledPopupValueRow {
            visible: !root.ethernet && Network.active && root.wifiStatus === "connected"
            icon: "signal"
            label: "Signal Strength:"
            value: root.networkStrength + "% (" + root.formatStrengthLabel(root.networkStrength) + ")"
        }

        StyledPopupValueRow {
            visible: Network.wifiConnecting
            icon: "pending"
            label: "Status:"
            value: "Connecting..."
        }

        StyledPopupValueRow {
            visible: root.wifiStatus === "connected"
            icon: "circle-check"
            label: "Status:"
            value: "Connected"
        }

        StyledPopupValueRow {
            visible: root.wifiStatus === "disconnected"
            icon: "circle-minus"
            label: "Status:"
            value: "Disconnected"
        }

        StyledPopupValueRow {
            visible: root.wifiStatus === "limited"
            icon: "triangle-exclamation-point"
            label: "Status:"
            value: "Limited Connectivity"
        }
    }
}
