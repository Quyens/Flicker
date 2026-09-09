import SwiftUI

/// Account settings and subscription management screen for Flicker (ROADMAP Phase 10).
public struct AccountSettingsView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel: ProfileViewModel
    @State private var streamOverCellular: Bool = true
    @State private var showPlanUpdatedToast: Bool = false
    
    public init(viewModel: ProfileViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? ProfileViewModel())
    }
    
    public var body: some View {
        ZStack {
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Header
                HStack(spacing: FlickerSpacing.medium) {
                    Button(action: { router.pop() }) {
                        Image(systemName: "arrow.left")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(FlickerColors.textPrimary)
                            .frame(width: 40, height: 40)
                            .background(FlickerColors.surfaceCard)
                            .clipShape(Circle())
                    }
                    .accessibilityLabel("Back")
                    
                    Text("Account Settings")
                        .font(FlickerTypography.titleLarge)
                        .foregroundStyle(FlickerColors.textPrimary)
                    
                    Spacer()
                }
                .padding(.horizontal, FlickerSpacing.large)
                .padding(.top, FlickerSpacing.small)
                .padding(.bottom, FlickerSpacing.medium)
                
                ScrollView {
                    VStack(spacing: FlickerSpacing.large) {
                        // 1. Account Info Section
                        if let user = viewModel.currentUser {
                            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                                Text("ACCOUNT INFORMATION")
                                    .font(FlickerTypography.caption.weight(.bold))
                                    .foregroundStyle(FlickerColors.textTertiary)
                                
                                VStack(spacing: 1) {
                                    settingsRow(title: "Name", value: user.name)
                                    Divider().background(FlickerColors.divider)
                                    settingsRow(title: "Email", value: user.email)
                                    Divider().background(FlickerColors.divider)
                                    settingsRow(title: "Member Since", value: formattedJoinedDate(user.joinedDate))
                                }
                                .background(FlickerColors.surfaceCard)
                                .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                            }
                        }
                        
                        // 2. Subscription Plan Section
                        VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                            Text("SUBSCRIPTION PLAN")
                                .font(FlickerTypography.caption.weight(.bold))
                                .foregroundStyle(FlickerColors.textTertiary)
                            
                            VStack(spacing: FlickerSpacing.small) {
                                ForEach(SubscriptionPlan.allCases) { plan in
                                    let isSelected = viewModel.currentUser?.subscriptionPlan == plan
                                    
                                    Button {
                                        Task {
                                            await viewModel.updateSubscriptionPlan(plan)
                                            showPlanUpdatedToast = true
                                        }
                                    } label: {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 2) {
                                                HStack(spacing: FlickerSpacing.small) {
                                                    Text(plan.rawValue)
                                                        .font(FlickerTypography.titleSmall)
                                                        .foregroundStyle(FlickerColors.textPrimary)
                                                    
                                                    Text(plan.badgeLabel)
                                                        .font(.system(size: 10, weight: .bold))
                                                        .padding(.horizontal, 6)
                                                        .padding(.vertical, 2)
                                                        .background(isSelected ? FlickerColors.brandPrimary : FlickerColors.surfaceGlass)
                                                        .clipShape(Capsule())
                                                        .foregroundStyle(.white)
                                                }
                                                
                                                Text(planDescription(plan))
                                                    .font(FlickerTypography.caption)
                                                    .foregroundStyle(FlickerColors.textSecondary)
                                            }
                                            
                                            Spacer()
                                            
                                            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                                .font(.system(size: 20))
                                                .foregroundStyle(isSelected ? FlickerColors.brandPrimary : FlickerColors.textTertiary)
                                        }
                                        .padding(FlickerSpacing.medium)
                                        .background(FlickerColors.surfaceCard)
                                        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                                                .stroke(isSelected ? FlickerColors.brandPrimary.opacity(0.6) : FlickerColors.borderSubtle, lineWidth: 1)
                                        )
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        
                        // 3. Playback Preferences Section
                        VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                            Text("STREAMING PREFERENCES")
                                .font(FlickerTypography.caption.weight(.bold))
                                .foregroundStyle(FlickerColors.textTertiary)
                            
                            VStack(spacing: 0) {
                                Toggle(isOn: $streamOverCellular) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Stream on Cellular Data")
                                            .font(FlickerTypography.bodyMedium)
                                            .foregroundStyle(FlickerColors.textPrimary)
                                        Text("Allow video playback over mobile networks")
                                            .font(FlickerTypography.caption)
                                            .foregroundStyle(FlickerColors.textTertiary)
                                    }
                                }
                                .tint(FlickerColors.brandPrimary)
                                .padding(FlickerSpacing.medium)
                            }
                            .background(FlickerColors.surfaceCard)
                            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                        }
                    }
                    .padding(FlickerSpacing.large)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .task {
            await viewModel.loadProfile()
        }
    }
    
    @ViewBuilder
    private func settingsRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(FlickerTypography.bodyMedium)
                .foregroundStyle(FlickerColors.textSecondary)
            Spacer()
            Text(value)
                .font(FlickerTypography.bodyMedium.weight(.semibold))
                .foregroundStyle(FlickerColors.textPrimary)
        }
        .padding(FlickerSpacing.medium)
    }
    
    private func formattedJoinedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    private func planDescription(_ plan: SubscriptionPlan) -> String {
        switch plan {
        case .free:
            return "Ad-supported discovery, standard audio"
        case .standard:
            return "1080p Full HD streaming, multi-device support"
        case .premium:
            return "4K Ultra HD + Dolby Atmos cinematic experience"
        }
    }
}
