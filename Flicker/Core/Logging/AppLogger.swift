import Foundation
import os

/// Unified structured logging for Flicker using Apple's native os.Logger.
/// Categories follow Section 20 of AGENTS.md: network, player, database, ui, analytics, general.
public enum AppLogger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.flicker.app"
    
    public static let network = Logger(subsystem: subsystem, category: "network")
    public static let player = Logger(subsystem: subsystem, category: "player")
    public static let database = Logger(subsystem: subsystem, category: "database")
    public static let ui = Logger(subsystem: subsystem, category: "ui")
    public static let analytics = Logger(subsystem: subsystem, category: "analytics")
    public static let general = Logger(subsystem: subsystem, category: "general")
}
