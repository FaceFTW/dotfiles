pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs
import qs.components
import qs.services
import Quickshell.Networking as QuickshellNetworking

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

        Connections {
            target: Network
            function onFriendlyWifiNetworksChanged() {
                if (wifiRefresh.rescanInProgress)
                    scanResultsDebounce.restart();
            }
        }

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
                property bool rescanInProgress: false

                function finishRescan() {
                    if (!rescanInProgress)
                        return;
                    rescanInProgress = false;
                    scanResultsDebounce.stop();
                    scanTimeout.stop();
                    refreshGlyph.rotation = 0;
                    console.log("Wi-Fi scan finished");
                }

                // The networking API has no one-shot scan-completed signal.
                Timer {
                    id: scanResultsDebounce
                    interval: 1000
                    onTriggered: wifiRefresh.finishRescan()
                }

                Timer {
                    id: scanTimeout
                    interval: 20000
                    onTriggered: wifiRefresh.finishRescan()
                }

                rootContentItem: Glyph {
                    id: refreshGlyph
                    anchors.fill: parent
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: "refresh-cw"

                    RotationAnimation {
                        target: refreshGlyph
                        property: "rotation"
                        from: 0
                        to: 360
                        duration: 1000
                        loops: Animation.Infinite
                        running: wifiRefresh.rescanInProgress
                        onStopped: refreshGlyph.rotation = 0
                    }
                }

                onClicked: {
                    if (rescanInProgress)
                        return;
                    rescanInProgress = true;
                    scanTimeout.restart();
                    console.log("Wi-Fi scan started");
                    Network.rescanWifi();
                }
            }
        }

        Repeater {
            model: Network.friendlyWifiNetworks

            delegate: ColumnLayout {
                id: networkEntry
                required property var modelData
                property bool expanded: false
                property bool passwordPromptVisible: false
                property bool passwordSubmitted: false
                property string connectionError: ""
                Layout.fillWidth: true
                spacing: 4

                function connectNetwork() {
                    passwordPromptVisible = false;
                    passwordSubmitted = false;
                    connectionError = "";
                    if (!modelData.known && supportsPsk()) {
                        connectionError = "Password required";
                        passwordPromptVisible = true;
                        return;
                    }
                    modelData.connect();
                }

                function submitPassword(password) {
                    if (!password)
                        return;
                    passwordSubmitted = true;
                    connectionError = "";
                    modelData.connectWithPsk(password);
                }

                function dismissPasswordPrompt() {
                    passwordPromptVisible = false;
                    if (connectionError !== "Incorrect password")
                        connectionError = "";
                }

                function supportsPsk() {
                    return modelData.security === QuickshellNetworking.WifiSecurityType.WpaPsk
                        || modelData.security === QuickshellNetworking.WifiSecurityType.Wpa2Psk
                        || modelData.security === QuickshellNetworking.WifiSecurityType.Sae;
                }

                Connections {
                    target: networkEntry.modelData

                    function onConnectionFailed(reason) {
                        if (reason !== QuickshellNetworking.ConnectionFailReason.NoSecrets)
                            return;
                        networkEntry.expanded = true;
                        if (!networkEntry.supportsPsk()) {
                            networkEntry.connectionError = "Password entry is not supported for this network";
                            return;
                        }
                        networkEntry.passwordPromptVisible = true;
                        networkEntry.connectionError = networkEntry.passwordSubmitted ? "Incorrect password" : "Password required";
                        networkEntry.passwordSubmitted = false;
                    }

                    function onConnectedChanged() {
                        if (!networkEntry.modelData.connected)
                            return;
                        networkEntry.passwordPromptVisible = false;
                        networkEntry.connectionError = "";
                    }
                }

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
                            visible: networkEntry.modelData.connected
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
                            visible: !networkEntry.modelData.connected && !networkEntry.passwordPromptVisible
                            rootContentItem: RowLayout {
                                Glyph {
                                    iconSize: 24
                                    text: "plug"
                                }

                                StyledText {
                                    text: "Connect"
                                }
                            }

                            onClicked: networkEntry.connectNetwork()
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
                            visible: !networkEntry.passwordPromptVisible && networkEntry.connectionError.length > 0
                            text: networkEntry.connectionError
                        }
                    }
                }

                LazyLoader {
                    active: networkEntry.passwordPromptVisible

                    component: PanelWindow {
                        id: passwordWindow
                        screen: networkEntry.QsWindow?.screen
                        color: "transparent"

                        anchors {
                            top: true
                            left: true
                            right: true
                            bottom: true
                        }

                        implicitWidth: screen.width
                        implicitHeight: screen.height
                        exclusionMode: ExclusionMode.Ignore
                        exclusiveZone: 0
                        WlrLayershell.namespace: "quickshell:network-password"
                        WlrLayershell.layer: WlrLayer.Overlay
                        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

                        Dialog {
                            id: passwordDialog
                            parent: Overlay.overlay
                            x: Math.max(0, (parent.width - width) / 2)
                            y: Math.max(0, (parent.height - height) / 2)
                            modal: true
                            focus: true
                            title: "Connect to " + networkEntry.modelData.name
                            standardButtons: Dialog.Ok | Dialog.Cancel

                            ColumnLayout {
                                TextField {
                                    id: passwordField
                                    implicitWidth: 260
                                    placeholderText: "Password"
                                    echoMode: TextInput.Password
                                    onAccepted: passwordDialog.accept()
                                }

                                StyledText {
                                    visible: networkEntry.connectionError.length > 0
                                    text: networkEntry.connectionError
                                }
                            }

                            Component.onCompleted: open()
                            onOpened: passwordField.forceActiveFocus()
                            onAccepted: {
                                const password = passwordField.text;
                                if (!password) {
                                    Qt.callLater(() => passwordDialog.open());
                                    return;
                                }
                                Qt.callLater(() => {
                                    networkEntry.passwordPromptVisible = false;
                                    networkEntry.submitPassword(password);
                                });
                            }
                            onRejected: networkEntry.dismissPasswordPrompt()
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
