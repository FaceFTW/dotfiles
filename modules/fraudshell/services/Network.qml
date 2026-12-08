pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Networking

Singleton {
	id: root

	readonly property var wifiDevice: Networking.devices.values.find(device => device.type === DeviceType.Wifi) ?? null
	readonly property var wiredDevice: Networking.devices.values.find(device => device.type === DeviceType.Wired) ?? null
	readonly property var wifiNetworks: wifiDevice?.networks.values ?? []
	readonly property WifiNetwork wifiConnectTarget: wifiNetworks.find(network => network.state === ConnectionState.Connecting) ?? null
	readonly property WifiNetwork active: wifiNetworks.find(network => network.connected) ?? null
	readonly property list<WifiNetwork> friendlyWifiNetworks: [...wifiNetworks].sort((a, b) => {
	    if (a.connected && !b.connected)
	        return -1;
	    if (!a.connected && b.connected)
	        return 1;
	    return b.signalStrength - a.signalStrength;
	})

	readonly property bool wifi: active !== null
	readonly property bool ethernet: wiredDevice?.connected ?? false
	readonly property bool wifiEnabled: Networking.wifiEnabled
	readonly property bool wifiScanning: wifiDevice?.scannerEnabled ?? false
	readonly property bool wifiConnecting: wifiConnectTarget !== null
	readonly property string wifiStatus: {
	    if (!wifiEnabled)
	        return "disabled";
	    if (wifiConnecting)
	        return "connecting";
	    if (active && (Networking.connectivity === NetworkConnectivity.Portal || Networking.connectivity === NetworkConnectivity.Limited))
	        return "limited";
	    if (active)
	        return "connected";
	    return "disconnected";
	}

	readonly property string networkName: ethernet ? (wiredDevice?.network?.name ?? "") : (active?.name ?? "")
	readonly property int networkStrength: Math.round((active?.signalStrength ?? 0) * 100)
	readonly property string glyph: ethernet ? "lan" : wifiStatus === "connected" ? (networkStrength > 83 ? "signal_wifi_4_bar" : networkStrength > 67 ? "network_wifi" : networkStrength > 50 ? "network_wifi_3_bar" : networkStrength > 33 ? "network_wifi_2_bar" : networkStrength > 17 ? "network_wifi_1_bar" : "signal_wifi_0_bar") : wifiStatus === "connecting" ? "signal_wifi_statusbar_not_connected" : wifiStatus === "disconnected" ? "wifi_find" : wifiStatus === "disabled" ? "signal_wifi_off" : "signal_wifi_bad"

	function enableWifi(enabled = true): void {
	    Networking.wifiEnabled = enabled;
	}

	function toggleWifi(): void {
	    enableWifi(!wifiEnabled);
	}

	function rescanWifi(): void {
	    if (wifiDevice)
	        wifiDevice.scannerEnabled = true;
	}

	function connectToWifiNetwork(network: WifiNetwork): void {
	    network.connect();
	}

	function disconnectWifiNetwork(): void {
	    if (active)
	        active.disconnect();
	}

	function openPublicWifiPortal(): void {
	    Quickshell.execDetached(["xdg-open", "https://nmcheck.gnome.org/"]);
	}
}
