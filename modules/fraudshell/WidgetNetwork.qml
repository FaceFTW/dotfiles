pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs
import qs.components
import qs.services

StyledWidget {
    id: root

    function networkIcon() {
        if (Network.ethernet)
            return "ethernet-port";
        if (!Network.wifiEnabled)
            return "wifi-off";
        if (Network.wifiStatus === "disconnected")
            return "wifi-off";
        if (Network.wifiStatus === "connecting")
            return "wifi-sync";
        if (Network.wifiStatus === "connected" && Network.active) {
            const strength = Network.active.signalStrength ?? 0;
            if (strength > 0.75)
                return "wifi";
            if (strength > 0.50)
                return "wifi-high";
            if (strength > 0.25)
                return "wifi-low";
            return "wifi-zero";
        }
        return "globe-x";
    }

    function formatStrengthLabel(strength) {
        if (strength >= 0.80)
            return "Excellent";
        if (strength >= 0.60)
            return "Good";
        if (strength >= 0.40)
            return "Fair";
        if (strength >= 0.20)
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
        implicitWidth: 300
        width: 300

        RowLayout {
            id: wifiClickPopupHeader
            Layout.fillWidth: true
            spacing: 5

            Glyph {
                Layout.alignment: Qt.AlignVCenter
                text: "wifi"
                iconSize: Sizes.font.larger
            }

            StyledText {
                text: "Wi-Fi"
                font.weight: Font.Bold
                font.pixelSize: Sizes.font.huge
                Layout.alignment: Qt.AlignVCenter
            }

            Item {
                Layout.fillWidth: true
            }

            StyledSwitch {
                id: wifiSwitch
                Layout.alignment: Qt.AlignVCenter
                Layout.minimumWidth: 48
                Layout.preferredWidth: 48
                Layout.maximumWidth: 48
                padding: 0
                implicitHeight: 24
                checked: Network.wifiEnabled
                onClicked: Network.enableWifi(wifiSwitch.checked)
            }

            StyledButton {
                id: wifiRefresh
                Layout.alignment: Qt.AlignVCenter
                Layout.fillWidth: false
                rootContentItem: Glyph {
                    anchors.fill: parent
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "refresh-cw"
                }
            }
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
                                const strength = networkEntry.modelData.signalStrength ?? 0;
                                if (strength > 0.75)
                                    return "signal-high";
                                if (strength > 0.50)
                                    return "signal-medium";
                                if (strength > 0.25)
                                    return "signal-low";
                                return "signal-zero";
                            }
                        }

                        StyledText {
                            text: networkEntry.modelData.name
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
                    id: networkOptionsCard
                    visible: networkEntry.expanded
                    Layout.fillWidth: true
                    implicitHeight: placeholderContent.implicitHeight + 16
                    color: "#000000"
                    border.color: "#FFFFFF"
                    border.width: 1

                    property bool showError: false
                    property string errorText: ""

                    Connections {
                        target: networkEntry.modelData
                        function onConnectionError(reason) {
                            networkOptionsCard.showError = true;
                            networkOptionsCard.errorText = reason.toString();
                        }
                    }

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
                            id: connectButton
                            visible: !networkEntry.modelData.connected
                            rootContentItem: RowLayout {
                                Glyph {
                                    iconSize: 24
                                    text: "plug"
                                }

                                StyledText {
                                    text: "Connect"
                                }
                            }

                            onClicked: networkEntry.modelData.connect()
                        }

                        StyledButton {
                            id: disconnectButton
                            visible: networkEntry.modelData.connected
                            rootContentItem: RowLayout {
                                Glyph {
                                    iconSize: 24
                                    text: "plug-x"
                                }

                                StyledText {
                                    text: "Disconnect"
                                }
                            }

                            onClicked: networkEntry.modelData.disconnect()
                        }

                        StyledText {
                            visible: networkOptionsCard.showError
                            text: networkOptionsCard.errorText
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
            icon: Network.ethernet ? "ethernet-port" : "wifi"
            label: "Connection Type:"
            value: Network.ethernet ? "Ethernet" : "Wi-Fi"
        }

        StyledPopupValueRow {
            visible: Network.networkName
            icon: "title"
            label: "Connection Name:"
            value: Network.networkName
        }

        StyledPopupValueRow {
            visible: !Network.ethernet && Network.active && Network.wifiStatus === "connected"
            icon: "signal"
            label: "Signal Strength:"
            value: Network.networkStrength + "% (" + root.formatStrengthLabel(Network.networkStrength) + ")"
        }

        StyledPopupValueRow {
            visible: Network.wifiConnecting
            icon: "pending"
            label: "Status:"
            value: "Connecting..."
        }

        StyledPopupValueRow {
            visible: Network.wifiStatus === "connected"
            icon: "circle-check"
            label: "Status:"
            value: "Connected"
        }

        StyledPopupValueRow {
            visible: Network.wifiStatus === "disconnected"
            icon: "circle-minus"
            label: "Status:"
            value: "Disconnected"
        }

        StyledPopupValueRow {
            visible: Network.wifiStatus === "limited"
            icon: "triangle-exclamation-point"
            label: "Status:"
            value: "Limited Connectivity"
        }
    }
}
