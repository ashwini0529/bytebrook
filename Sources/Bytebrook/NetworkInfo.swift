import Darwin
import SystemConfiguration

/// Addresses for the connection that currently carries internet traffic.
struct NetworkInfo: Equatable, Sendable {
    var interface: String?
    var interfaceName: String?
    var ipv4: String?
    var ipv6: String?
    var router: String?
    var dnsServers: [String] = []

    static func read() -> NetworkInfo {
        let ipv4 = dynamicStoreValue("State:/Network/Global/IPv4")
        let ipv6 = dynamicStoreValue("State:/Network/Global/IPv6")
        let dns = dynamicStoreValue("State:/Network/Global/DNS")

        var info = NetworkInfo()
        guard let interface = (ipv4?["PrimaryInterface"] ?? ipv6?["PrimaryInterface"]) as? String else {
            return info
        }
        info.interface = interface
        info.interfaceName = displayName(of: interface)
        info.router = (ipv4?["Router"] ?? ipv6?["Router"]) as? String
        info.dnsServers = dns?["ServerAddresses"] as? [String] ?? []
        (info.ipv4, info.ipv6) = addresses(of: interface)
        return info
    }

    private static func dynamicStoreValue(_ key: String) -> [String: Any]? {
        SCDynamicStoreCopyValue(nil, key as CFString) as? [String: Any]
    }

    private static func displayName(of interface: String) -> String? {
        let all = SCNetworkInterfaceCopyAll() as? [SCNetworkInterface] ?? []
        let match = all.first { SCNetworkInterfaceGetBSDName($0) as String? == interface }
        if let match, let name = SCNetworkInterfaceGetLocalizedDisplayName(match) {
            return name as String
        }
        let isTunnel = ["utun", "ipsec", "ppp"].contains { interface.hasPrefix($0) }
        return isTunnel ? "VPN" : nil
    }

    private static func addresses(of interface: String) -> (ipv4: String?, ipv6: String?) {
        var list: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&list) == 0 else { return (nil, nil) }
        defer { freeifaddrs(list) }

        var ipv4: String?
        var ipv6: String?
        for entry in sequence(first: list, next: { $0?.pointee.ifa_next }) {
            guard let entry = entry?.pointee, let address = entry.ifa_addr,
                  String(cString: entry.ifa_name) == interface else { continue }
            switch Int32(address.pointee.sa_family) {
            case AF_INET:
                ipv4 = ipv4 ?? numericHost(address)
            case AF_INET6:
                // Skip link-local addresses, which only work on the local network.
                if let host = numericHost(address), !host.hasPrefix("fe80") {
                    ipv6 = ipv6 ?? host
                }
            default:
                break
            }
        }
        return (ipv4, ipv6)
    }

    private static func numericHost(_ address: UnsafeMutablePointer<sockaddr>) -> String? {
        var buffer = [CChar](repeating: 0, count: Int(NI_MAXHOST))
        let result = getnameinfo(
            address, socklen_t(address.pointee.sa_len),
            &buffer, socklen_t(buffer.count), nil, 0, NI_NUMERICHOST
        )
        guard result == 0 else { return nil }
        return buffer.withUnsafeBufferPointer { $0.baseAddress.map { String(cString: $0) } }
    }
}
