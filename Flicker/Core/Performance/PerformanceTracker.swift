import Foundation
import UIKit

/// Lightweight performance profiling and diagnostic measurement utility (ROADMAP Phase 18).
public final class PerformanceTracker: @unchecked Sendable {
    public static let shared = PerformanceTracker()
    
    private let launchStartTime: CFAbsoluteTime
    private var isLaunchReported: Bool = false
    
    private init() {
        self.launchStartTime = CFAbsoluteTimeGetCurrent()
    }
    
    /// Records the moment the initial UI screen finishes rendering to measure cold launch time.
    public func recordFirstScreenRendered() {
        guard !isLaunchReported else { return }
        isLaunchReported = true
        
        let elapsed = (CFAbsoluteTimeGetCurrent() - launchStartTime) * 1000.0
        AppLogger.general.info("⚡️ [Performance] Cold App Launch Duration: \(String(format: "%.1f", elapsed)) ms")
    }
    
    /// Returns current physical memory usage in megabytes.
    public func currentMemoryUsageMB() -> Double {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size / 4)
        
        let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_, task_flavor_t(MACH_TASK_BASIC_INFO), $0, &count)
            }
        }
        
        if kerr == KERN_SUCCESS {
            return Double(info.resident_size) / (1024.0 * 1024.0)
        } else {
            return 0.0
        }
    }
    
    /// Logs current memory usage diagnostic.
    public func logMemoryFootprint(tag: String) {
        let usage = currentMemoryUsageMB()
        AppLogger.general.info("💾 [Performance] Memory Footprint [\(tag)]: \(String(format: "%.1f", usage)) MB")
    }
}
