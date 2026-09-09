import Foundation
import Network
import Observation

/// Network reachability status and interruption monitor using Apple's Network.framework (AGENTS.md Section 7 & ROADMAP Phase 20).
@Observable
public final class NetworkMonitor: @unchecked Sendable {
    public static let shared = NetworkMonitor()
    
    public private(set) var isConnected: Bool = true
    public private(set) var isCellular: Bool = false
    public private(set) var isExpensive: Bool = false
    
    private let monitor: NWPathMonitor
    private let queue = DispatchQueue(label: "com.flicker.network.monitor", qos: .utility)
    
    private init() {
        self.monitor = NWPathMonitor()
        self.monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor [weak self] in
                guard let self else { return }
                let connected = path.status == .satisfied
                let cellular = path.usesInterfaceType(.cellular)
                let expensive = path.isExpensive
                
                if self.isConnected != connected {
                    if connected {
                        AppLogger.network.info("🌐 [NetworkMonitor] Internet connection restored.")
                    } else {
                        AppLogger.network.warning("⚠️ [NetworkMonitor] Network connection lost. Offline mode active.")
                    }
                }
                
                self.isConnected = connected
                self.isCellular = cellular
                self.isExpensive = expensive
            }
        }
        self.monitor.start(queue: queue)
    }
    
    deinit {
        monitor.cancel()
    }
}
