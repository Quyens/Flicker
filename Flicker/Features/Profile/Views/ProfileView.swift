import SwiftUI

/// Main User Profile and Account management screen for Flicker (ROADMAP Phase 10).
public struct ProfileView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel: ProfileViewModel
    
    public init(viewModel: ProfileViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? ProfileViewModel())
    }
    
    public var body: some View {
        ZStack {
            // Background
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            // Atmospheric glow
            RadialGradient(
                colors: [FlickerColors.brandPrimary.opacity(0.12), Color.clear],
                center: .top,
                startRadius: 10,
                endRadius: 300
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Header Bar
                topHeaderBar
                    .padding(.horizontal, FlickerSpacing.large)
                    .padding(.top, FlickerSpacing.small)
                    .padding(.bottom, FlickerSpacing.medium)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: FlickerSpacing.large) {
                        if let user = viewModel.currentUser {
                            authenticatedProfileContent(user)
                        } else {
                            guestProfileContent
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.large)
                    .padding(.bottom, FlickerSpacing.xxxLarge)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .sheet(isPresented: $viewModel.isEditProfilePresented) {
            if let user = viewModel.currentUser {
                EditProfileSheet(user: user) { newName, newAvatarURL in
                    Task { await viewModel.updateProfile(name: newName, avatarURL: newAvatarURL) }
                } onDismiss: {
                    viewModel.isEditProfilePresented = false
                }
            }
        }
        .alert("Log Out", isPresented: $viewModel.showLogoutAlert) {
            Button("Log Out", role: .destructive) {
                Task { await viewModel.logout() }
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to sign out of your Flicker account?")
        }
        .task {
            await viewModel.loadProfile()
        }
    }
    
    // MARK: - Top Header Bar
    private var topHeaderBar: some View {
        HStack {
            Button(action: { router.pop() }) {
                Image(systemName: "arrow.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(FlickerColors.textPrimary)
                    .frame(width: 40, height: 40)
                    .background(FlickerColors.surfaceCard)
                    .clipShape(Circle())
            }
            .accessibilityLabel("Back")
            
            Text("Profile")
                .font(FlickerTypography.titleLarge)
                .foregroundStyle(FlickerColors.textPrimary)
            
            Spacer()
            
            if viewModel.currentUser != nil {
                Button(action: { viewModel.isEditProfilePresented = true }) {
                    Image(systemName: "pencil")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(FlickerColors.textPrimary)
                        .frame(width: 40, height: 40)
                        .background(FlickerColors.surfaceCard)
                        .clipShape(Circle())
                }
                .accessibilityLabel("Edit Profile")
            }
        }
    }
    
    // MARK: - Authenticated Profile Content
    @ViewBuilder
    private func authenticatedProfileContent(_ user: User) -> some View {
        ProfileHeaderCard(
            user: user,
            watchlistCount: viewModel.watchlistCount,
            historyCount: viewModel.historyCount,
            onWatchlistTap: { router.navigate(to: .watchlist) },
            onHistoryTap: { router.navigate(to: .history) }
        )
        
        // Settings Menu
        VStack(spacing: 1) {
            ProfileMenuRow(
                title: "Account Settings",
                icon: "person.crop.circle",
                action: { router.navigate(to: .accountSettings) }
            )
            Divider().background(FlickerColors.divider)
            ProfileMenuRow(
                title: "My Watchlist",
                icon: FlickerIcons.watchlist,
                badge: "\(viewModel.watchlistCount)",
                action: { router.navigate(to: .watchlist) }
            )
            Divider().background(FlickerColors.divider)
            ProfileMenuRow(
                title: "Watch History",
                icon: "clock.arrow.circlepath",
                badge: "\(viewModel.historyCount)",
                action: { router.navigate(to: .history) }
            )
            Divider().background(FlickerColors.divider)
            ProfileMenuRow(
                title: "Offline Downloads",
                icon: "arrow.down.circle",
                action: { router.navigate(to: .downloads) }
            )
            Divider().background(FlickerColors.divider)
            ProfileMenuRow(
                title: "Smart Recommendations",
                icon: "sparkles",
                action: { router.navigate(to: .recommendations) }
            )
            Divider().background(FlickerColors.divider)
            ProfileMenuRow(
                title: "Gói Thuê Bao Flicker VIP",
                icon: "crown.fill",
                badge: "NÂNG CẤP",
                action: { router.navigate(to: .paywall) }
            )
            Divider().background(FlickerColors.divider)
            ProfileMenuRow(
                title: "Thống Kê Sử Dụng & Quyền Riêng Tư",
                icon: "chart.bar.xaxis",
                action: { router.navigate(to: .usageInsights) }
            )
            Divider().background(FlickerColors.divider)
            ProfileMenuRow(
                title: "Chính Sách & Điều Khoản",
                icon: "doc.text.fill",
                action: { router.navigate(to: .legalInformation(tab: .privacy)) }
            )
            Divider().background(FlickerColors.divider)
            ProfileMenuRow(
                title: "Trung Tâm Trợ Giúp & FAQ",
                icon: "questionmark.circle.fill",
                action: { router.navigate(to: .legalInformation(tab: .support)) }
            )
        }
        .background(FlickerColors.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
        
        // Log Out Button
        Button(action: { viewModel.showLogoutAlert = true }) {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 15))
                Text("Log Out")
                    .font(FlickerTypography.bodyMedium.weight(.semibold))
            }
            .foregroundStyle(FlickerColors.error)
            .frame(maxWidth: .infinity)
            .padding(.vertical, FlickerSpacing.medium)
            .background(FlickerColors.error.opacity(0.12))
            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
            .overlay(
                RoundedRectangle(cornerRadius: FlickerRadius.medium)
                    .stroke(FlickerColors.error.opacity(0.3), lineWidth: 1)
            )
        }
        .accessibilityLabel("Log out of account")
    }
    
    // MARK: - Guest Profile Content
    @ViewBuilder
    private var guestProfileContent: some View {
        VStack(spacing: FlickerSpacing.xLarge) {
            Spacer(minLength: 20)
            
            Circle()
                .fill(FlickerColors.surfaceCard)
                .frame(width: 90, height: 90)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 40))
                        .foregroundStyle(FlickerColors.textTertiary)
                )
                .overlay(
                    Circle().stroke(FlickerColors.borderSubtle, lineWidth: 1)
                )
            
            VStack(spacing: FlickerSpacing.small) {
                Text("Welcome to Flicker")
                    .font(FlickerTypography.titleLarge)
                    .foregroundStyle(FlickerColors.textPrimary)
                
                Text("Sign in to sync your saved watchlist, track continue watching progress, and access 4K UHD streaming.")
                    .font(FlickerTypography.bodyMedium)
                    .foregroundStyle(FlickerColors.textSecondary)
                    .multilineTextAlignment(.center)
            }
            
            FlickerButton(
                title: "Sign In / Register",
                icon: "arrow.right",
                style: .primary,
                size: .large
            ) {
                router.navigate(to: .login)
            }
            
            Spacer(minLength: 20)
        }
        .padding(FlickerSpacing.xLarge)
        .background(FlickerColors.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.large))
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.large)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
        
        VStack(spacing: 1) {
            ProfileMenuRow(
                title: "Chính Sách & Điều Khoản",
                icon: "doc.text.fill",
                action: { router.navigate(to: .legalInformation(tab: .privacy)) }
            )
            Divider().background(FlickerColors.divider)
            ProfileMenuRow(
                title: "Trung Tâm Trợ Giúp & FAQ",
                icon: "questionmark.circle.fill",
                action: { router.navigate(to: .legalInformation(tab: .support)) }
            )
        }
        .background(FlickerColors.surfaceCard)
        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
    }
}
