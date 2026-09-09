import SwiftUI

/// Full screen / sheet Notification Center displaying alerts, unread counts, and routing to titles.
public struct NotificationsCenterView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel = NotificationsViewModel()
    
    public init() {}
    
    public var body: some View {
        ZStack {
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header & Filter Bar
                headerSection
                
                // Content
                ScrollView {
                    VStack(spacing: FlickerSpacing.small) {
                        switch viewModel.state {
                        case .idle, .loading:
                            ProgressView()
                                .tint(FlickerColors.brandPrimary)
                                .frame(maxWidth: .infinity, minHeight: 200)
                        case .loaded(let notifications, _):
                            LazyVStack(spacing: FlickerSpacing.small) {
                                ForEach(notifications) { notif in
                                    NotificationRowView(
                                        notification: notif,
                                        onTap: {
                                            Task { await viewModel.markAsRead(notification: notif) }
                                            if let movieId = notif.targetMovieId {
                                                router.navigate(to: .movieDetail(id: movieId))
                                            }
                                        },
                                        onDelete: {
                                            Task { await viewModel.deleteNotification(notification: notif) }
                                        }
                                    )
                                }
                            }
                        case .empty:
                            emptyStateView
                        case .error(let message):
                            FlickerErrorView(message: message) {
                                Task { await viewModel.loadNotifications() }
                            }
                            .padding(.top, 40)
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.medium)
                    .padding(.top, FlickerSpacing.small)
                    .padding(.bottom, FlickerSpacing.xxxLarge)
                }
                .refreshable {
                    await viewModel.loadNotifications()
                }
            }
        }
        .navigationTitle("Notifications")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 12) {
                    if viewModel.unreadCount > 0 {
                        Button("Read All") {
                            Task { await viewModel.markAllAsRead() }
                        }
                        .font(FlickerTypography.caption.weight(.bold))
                        .foregroundColor(FlickerColors.brandPrimary)
                    }
                    
                    Button {
                        viewModel.isPreferencesSheetPresented = true
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(FlickerColors.textSecondary)
                    }
                }
            }
        }
        .sheet(isPresented: $viewModel.isPreferencesSheetPresented) {
            NotificationPreferencesSheet(
                initialPreferences: viewModel.preferences,
                onSave: { newPrefs in
                    await viewModel.savePreferences(newPrefs)
                },
                onTestAlert: {
                    await viewModel.scheduleDemoAlert()
                },
                onRequestPermission: {
                    await viewModel.requestAuthorization()
                }
            )
        }
        .task {
            await viewModel.loadNotifications()
        }
    }
    
    // MARK: - Header Section
    
    private var headerSection: some View {
        HStack(spacing: FlickerSpacing.small) {
            // Filter Pills: All vs Unread
            filterPill(title: "All", isSelected: !viewModel.filterUnreadOnly) {
                viewModel.filterUnreadOnly = false
            }
            
            filterPill(
                title: viewModel.unreadCount > 0 ? "Unread (\(viewModel.unreadCount))" : "Unread",
                isSelected: viewModel.filterUnreadOnly
            ) {
                viewModel.filterUnreadOnly = true
            }
            
            Spacer()
            
            if case .loaded(let list, _) = viewModel.state, !list.isEmpty {
                Button("Clear All") {
                    Task { await viewModel.clearAll() }
                }
                .font(FlickerTypography.caption)
                .foregroundColor(FlickerColors.textTertiary)
            }
        }
        .padding(.horizontal, FlickerSpacing.medium)
        .padding(.vertical, FlickerSpacing.small)
    }
    
    private func filterPill(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(FlickerTypography.caption.weight(.bold))
                .foregroundColor(isSelected ? .white : FlickerColors.textSecondary)
                .padding(.horizontal, FlickerSpacing.medium)
                .padding(.vertical, 7)
                .background(
                    isSelected
                    ? FlickerColors.brandPrimary
                    : FlickerColors.surfaceCard
                )
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Color.clear : FlickerColors.borderSubtle, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: FlickerSpacing.large) {
            ZStack {
                Circle()
                    .fill(FlickerColors.surfaceCard)
                    .frame(width: 80, height: 80)
                Image(systemName: "bell.slash.fill")
                    .font(.system(size: 32))
                    .foregroundColor(FlickerColors.textTertiary)
            }
            .padding(.top, 50)
            
            VStack(spacing: 4) {
                Text(viewModel.filterUnreadOnly ? "No Unread Notifications" : "You're All Caught Up")
                    .font(FlickerTypography.titleMedium)
                    .foregroundColor(FlickerColors.textPrimary)
                Text("New releases, watchlist alerts and continue watching reminders will appear here.")
                    .font(FlickerTypography.bodySmall)
                    .foregroundColor(FlickerColors.textTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, FlickerSpacing.large)
            }
        }
    }
}
