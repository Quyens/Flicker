import SwiftUI

/// Sheet allowing users to toggle specific notification channels and test delivery.
public struct NotificationPreferencesSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    let initialPreferences: NotificationPreferences
    let onSave: (NotificationPreferences) async -> Void
    let onTestAlert: () async -> Void
    let onRequestPermission: () async -> Bool
    
    @State private var preferences: NotificationPreferences
    @State private var permissionStatusMessage: String? = nil
    
    public init(
        initialPreferences: NotificationPreferences,
        onSave: @escaping (NotificationPreferences) async -> Void,
        onTestAlert: @escaping () async -> Void,
        onRequestPermission: @escaping () async -> Bool
    ) {
        self.initialPreferences = initialPreferences
        self.onSave = onSave
        self.onTestAlert = onTestAlert
        self.onRequestPermission = onRequestPermission
        self._preferences = State(initialValue: initialPreferences)
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: FlickerSpacing.large) {
                    // Headline
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Notification Channels")
                            .font(FlickerTypography.titleSmall)
                            .foregroundColor(FlickerColors.textPrimary)
                        Text("Choose what cinematic updates you want to receive on your device.")
                            .font(FlickerTypography.caption)
                            .foregroundColor(FlickerColors.textTertiary)
                    }
                    
                    // Toggles Group
                    VStack(spacing: FlickerSpacing.small) {
                        preferenceToggle(
                            title: "New Movies",
                            subtitle: "When major cinematic titles and blockbusters arrive",
                            icon: "film.fill",
                            color: FlickerColors.brandPrimary,
                            isOn: $preferences.newMovies
                        )
                        
                        preferenceToggle(
                            title: "New Episodes",
                            subtitle: "When new episodes of followed TV series are released",
                            icon: "tv.fill",
                            color: Color.purple,
                            isOn: $preferences.newEpisodes
                        )
                        
                        preferenceToggle(
                            title: "Watchlist Releases",
                            subtitle: "When titles saved in your Watchlist become playable",
                            icon: "bookmark.fill",
                            color: FlickerColors.brandSecondary,
                            isOn: $preferences.watchlistReleases
                        )
                        
                        preferenceToggle(
                            title: "Continue Watching",
                            subtitle: "Helpful reminders to resume unfinished movies",
                            icon: "play.circle.fill",
                            color: Color.cyan,
                            isOn: $preferences.continueWatchingReminders
                        )
                    }
                    
                    Divider().background(FlickerColors.divider)
                    
                    // System Permissions & Test Actions
                    VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
                        Text("System Permissions & Testing")
                            .font(FlickerTypography.titleSmall)
                            .foregroundColor(FlickerColors.textPrimary)
                        
                        Button {
                            Task {
                                let granted = await onRequestPermission()
                                permissionStatusMessage = granted ? "iOS Notification permission is granted." : "Permission denied or restricted in iOS Settings."
                            }
                        } label: {
                            HStack {
                                Image(systemName: "bell.badge.fill")
                                    .foregroundColor(FlickerColors.brandPrimary)
                                Text("Request System Permission")
                                    .font(FlickerTypography.bodyMedium)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12))
                                    .foregroundColor(FlickerColors.textTertiary)
                            }
                            .padding(FlickerSpacing.medium)
                            .background(FlickerColors.surfaceCard)
                            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                        }
                        .buttonStyle(.plain)
                        
                        Button {
                            Task {
                                await onTestAlert()
                                permissionStatusMessage = "Sent test alert! Check in-app list or banner."
                            }
                        } label: {
                            HStack {
                                Image(systemName: "paperplane.fill")
                                    .foregroundColor(FlickerColors.brandSecondary)
                                Text("Trigger Test Watchlist Alert")
                                    .font(FlickerTypography.bodyMedium)
                                Spacer()
                                Text("2s delay")
                                    .font(FlickerTypography.caption)
                                    .foregroundColor(FlickerColors.textTertiary)
                            }
                            .padding(FlickerSpacing.medium)
                            .background(FlickerColors.surfaceCard)
                            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                        }
                        .buttonStyle(.plain)
                        
                        if let status = permissionStatusMessage {
                            Text(status)
                                .font(FlickerTypography.caption)
                                .foregroundColor(FlickerColors.textSecondary)
                        }
                    }
                }
                .padding(FlickerSpacing.medium)
            }
            .background(FlickerColors.backgroundPrimary.ignoresSafeArea())
            .navigationTitle("Notification Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(FlickerColors.textSecondary)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task {
                            await onSave(preferences)
                            dismiss()
                        }
                    }
                    .font(FlickerTypography.bodyMedium.weight(.bold))
                    .foregroundColor(FlickerColors.brandPrimary)
                }
            }
        }
        .presentationDetents([.fraction(0.85), .large])
        .presentationDragIndicator(.visible)
    }
    
    private func preferenceToggle(
        title: String,
        subtitle: String,
        icon: String,
        color: Color,
        isOn: Binding<Bool>
    ) -> some View {
        HStack(spacing: FlickerSpacing.medium) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.18))
                    .frame(width: 38, height: 38)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(FlickerTypography.bodyMedium.weight(.semibold))
                    .foregroundColor(FlickerColors.textPrimary)
                Text(subtitle)
                    .font(FlickerTypography.caption)
                    .foregroundColor(FlickerColors.textTertiary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            Toggle("", isOn: isOn)
                .tint(FlickerColors.brandPrimary)
                .labelsHidden()
        }
        .padding(FlickerSpacing.medium)
        .background(FlickerColors.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
    }
}
