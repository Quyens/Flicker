import SwiftUI

/// Non-intrusive animated status banner notifying user of network interruptions and reconnection (ROADMAP Phase 20).
public struct FlickerNetworkBanner: View {
    @State private var monitor = NetworkMonitor.shared
    @State private var showReconnected: Bool = false
    @State private var previousStatus: Bool = true
    
    public init() {}
    
    public var body: some View {
        Group {
            if !monitor.isConnected {
                // Disconnected banner
                HStack(spacing: FlickerSpacing.small) {
                    Image(systemName: "wifi.slash")
                        .font(.system(size: 14, weight: .bold))
                    Text("Mất kết nối Internet — Bạn vẫn có thể xem phim đã tải về.")
                        .font(FlickerTypography.caption)
                        .fontWeight(.medium)
                    Spacer()
                }
                .foregroundStyle(Color.white)
                .padding(.horizontal, FlickerSpacing.medium)
                .padding(.vertical, FlickerSpacing.xSmall)
                .background(Color.orange.opacity(0.9))
                .cornerRadius(FlickerRadius.small)
                .padding(.horizontal, FlickerSpacing.large)
                .transition(.move(edge: .top).combined(with: .opacity))
            } else if showReconnected {
                // Briefly show green reconnection confirmation
                HStack(spacing: FlickerSpacing.small) {
                    Image(systemName: "wifi")
                        .font(.system(size: 14, weight: .bold))
                    Text("Đã khôi phục kết nối Internet.")
                        .font(FlickerTypography.caption)
                        .fontWeight(.medium)
                    Spacer()
                }
                .foregroundStyle(Color.white)
                .padding(.horizontal, FlickerSpacing.medium)
                .padding(.vertical, FlickerSpacing.xSmall)
                .background(Color.green.opacity(0.9))
                .cornerRadius(FlickerRadius.small)
                .padding(.horizontal, FlickerSpacing.large)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: monitor.isConnected)
        .animation(.easeInOut(duration: 0.3), value: showReconnected)
        .onChange(of: monitor.isConnected) { oldValue, newValue in
            if oldValue == false && newValue == true {
                showReconnected = true
                Task {
                    try? await Task.sleep(nanoseconds: 3_000_000_000)
                    showReconnected = false
                }
            }
        }
    }
}
