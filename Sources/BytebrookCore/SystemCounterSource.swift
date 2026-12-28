import Darwin

/// Reads cumulative byte counters for the Mac's physical network interfaces.
///
/// This uses the interface MIB (`IFMIB_IFDATA`). The better known alternatives,
/// `getifaddrs` and `NET_RT_IFLIST2`, give third-party apps counters that wrap
/// at 4 GiB, and the latter also rounds them to 1 KiB.
public struct SystemCounterSource: Sendable {
    public struct ReadError: Error, Equatable {
        public let code: Int32
    }

    public init() {}

    public func read() throws -> [String: ByteCount] {
        guard let list = if_nameindex() else { throw ReadError(code: errno) }
        defer { if_freenameindex(list) }

        var counters: [String: ByteCount] = [:]
        var entry = list
        while entry.pointee.if_index != 0, let namePointer = entry.pointee.if_name {
            let name = String(cString: namePointer)
            // An interface can vanish between listing and reading it, so skip failures.
            if Self.isPhysical(name), let count = Self.count(forInterface: entry.pointee.if_index) {
                counters[name] = count
            }
            entry += 1
        }
        return counters
    }

    /// Wi-Fi, Ethernet and phone tethering all appear as `en<number>`. Tunnels and
    /// bridges carry traffic that already passed through one of these, so counting
    /// them too would count it twice.
    static func isPhysical(_ name: String) -> Bool {
        let suffix = name.dropFirst(2)
        return name.hasPrefix("en") && !suffix.isEmpty && suffix.allSatisfy(\.isNumber)
    }

    private static func count(forInterface index: UInt32) -> ByteCount? {
        var mib: [Int32] = [
            CTL_NET, PF_LINK, NETLINK_GENERIC, IFMIB_IFDATA, Int32(index), IFDATA_GENERAL,
        ]
        var data = ifmibdata()
        var size = MemoryLayout<ifmibdata>.size
        guard sysctl(&mib, UInt32(mib.count), &data, &size, nil, 0) == 0 else { return nil }
        return ByteCount(received: data.ifmd_data.ifi_ibytes, sent: data.ifmd_data.ifi_obytes)
    }
}
