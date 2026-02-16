import Foundation

enum NetworkPolicyError: LocalizedError {
    case blockedByOfflineMode(String)

    var errorDescription: String? {
        switch self {
        case let .blockedByOfflineMode(urlString):
            return "Offline Mode blocked network request to \(urlString)"
        }
    }
}

enum NetworkPolicy {
    static func enforce(url: URL) throws {
        guard SettingsStore.shared.offlineModeEnabled else { return }
        guard self.isLocal(url) else {
            throw NetworkPolicyError.blockedByOfflineMode(url.absoluteString)
        }
    }

    static func enforce(urlString: String) throws {
        guard let url = URL(string: urlString) else { return }
        try self.enforce(url: url)
    }

    static func isLocal(_ url: URL) -> Bool {
        // Non-network schemes are considered local/safe for this policy.
        guard let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https" else {
            return true
        }

        guard let host = url.host?.lowercased() else { return false }

        if host == "localhost" || host == "127.0.0.1" { return true }
        if host.hasPrefix("127.") || host.hasPrefix("10.") || host.hasPrefix("192.168.") { return true }

        if host.hasPrefix("172.") {
            let components = host.split(separator: ".")
            if components.count >= 2,
               let secondOctet = Int(components[1]),
               secondOctet >= 16 && secondOctet <= 31
            {
                return true
            }
        }

        return false
    }
}
