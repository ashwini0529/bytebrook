import Observation

/// Wi-Fi and network details for the popover.
@MainActor
@Observable
final class ConnectionModel {
    enum PublicIP: Equatable {
        case hidden, loading, failed
        case address(String)
    }

    private(set) var wifi = WiFiInfo()
    private(set) var network = NetworkInfo()
    private(set) var publicIP = PublicIP.hidden

    /// Refreshes every two seconds until the surrounding task is cancelled.
    func keepRefreshing() async {
        // The public address can change without any visible change on this Mac,
        // so do not show an old answer when the popover opens again.
        if publicIP != .loading { publicIP = .hidden }
        while !Task.isCancelled {
            await refresh()
            try? await Task.sleep(for: .seconds(2))
        }
    }

    func lookUpPublicIP() async {
        guard publicIP != .loading else { return }
        publicIP = .loading
        let networkAtStart = network
        let result = try? await PublicIPLookup.fetch()
        // Ignore an answer that belongs to a network we have since left.
        guard network == networkAtStart else {
            publicIP = .hidden
            return
        }
        publicIP = result.map(PublicIP.address) ?? .failed
    }

    private func refresh() async {
        let (wifi, network) = await Task.detached { (WiFiInfo.read(), NetworkInfo.read()) }.value
        if network != self.network {
            self.network = network
            if publicIP != .loading { publicIP = .hidden }
        }
        if wifi != self.wifi { self.wifi = wifi }
    }
}
