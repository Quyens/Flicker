import SwiftUI

/// Account registration screen for Flicker (ROADMAP Phase 10).
public struct RegisterView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel: AuthViewModel
    
    public init(viewModel: AuthViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? AuthViewModel())
    }
    
    public var body: some View {
        ZStack {
            // Background
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            RadialGradient(
                colors: [FlickerColors.brandPrimary.opacity(0.15), Color.clear],
                center: .top,
                startRadius: 20,
                endRadius: 350
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: FlickerSpacing.xLarge) {
                    // Top Bar Back Button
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
                        Spacer()
                    }
                    .padding(.horizontal, FlickerSpacing.large)
                    
                    // Brand Title
                    VStack(spacing: FlickerSpacing.small) {
                        Text("Create Account")
                            .font(FlickerTypography.titleLarge)
                            .foregroundStyle(FlickerColors.textPrimary)
                        
                        Text("Join Flicker to enjoy cinematic streaming, sync watchlists across devices, and unlock HD & 4K experiences.")
                            .font(FlickerTypography.bodySmall)
                            .foregroundStyle(FlickerColors.textSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, FlickerSpacing.large)
                    }
                    
                    // Error Message Banner
                    if case .error(let message) = viewModel.state {
                        HStack(spacing: FlickerSpacing.small) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(FlickerColors.error)
                            Text(message)
                                .font(FlickerTypography.bodySmall)
                                .foregroundStyle(FlickerColors.error)
                            Spacer()
                        }
                        .padding(FlickerSpacing.medium)
                        .background(FlickerColors.error.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                        .padding(.horizontal, FlickerSpacing.large)
                    }
                    
                    // Input Fields Card
                    VStack(spacing: FlickerSpacing.medium) {
                        // Full Name
                        HStack(spacing: FlickerSpacing.small) {
                            Image(systemName: "person.fill")
                                .font(.system(size: 15))
                                .foregroundStyle(FlickerColors.textTertiary)
                                .frame(width: 20)
                            
                            TextField("Full Name", text: $viewModel.name)
                                .font(FlickerTypography.bodyMedium)
                                .foregroundStyle(FlickerColors.textPrimary)
                                .disableAutocorrection(true)
                        }
                        .padding(FlickerSpacing.medium)
                        .background(FlickerColors.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                        .overlay(
                            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                        )
                        
                        // Email Field
                        HStack(spacing: FlickerSpacing.small) {
                            Image(systemName: "envelope.fill")
                                .font(.system(size: 15))
                                .foregroundStyle(FlickerColors.textTertiary)
                                .frame(width: 20)
                            
                            TextField("Email address", text: $viewModel.email)
                                .font(FlickerTypography.bodyMedium)
                                .foregroundStyle(FlickerColors.textPrimary)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                .disableAutocorrection(true)
                        }
                        .padding(FlickerSpacing.medium)
                        .background(FlickerColors.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                        .overlay(
                            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                        )
                        
                        // Password Field
                        HStack(spacing: FlickerSpacing.small) {
                            Image(systemName: "lock.fill")
                                .font(.system(size: 15))
                                .foregroundStyle(FlickerColors.textTertiary)
                                .frame(width: 20)
                            
                            SecureField("Password (min 6 chars)", text: $viewModel.password)
                                .font(FlickerTypography.bodyMedium)
                                .foregroundStyle(FlickerColors.textPrimary)
                        }
                        .padding(FlickerSpacing.medium)
                        .background(FlickerColors.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                        .overlay(
                            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                        )
                        
                        // Confirm Password Field
                        HStack(spacing: FlickerSpacing.small) {
                            Image(systemName: "lock.shield.fill")
                                .font(.system(size: 15))
                                .foregroundStyle(FlickerColors.textTertiary)
                                .frame(width: 20)
                            
                            SecureField("Confirm Password", text: $viewModel.confirmPassword)
                                .font(FlickerTypography.bodyMedium)
                                .foregroundStyle(FlickerColors.textPrimary)
                        }
                        .padding(FlickerSpacing.medium)
                        .background(FlickerColors.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                        .overlay(
                            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                        )
                    }
                    .padding(.horizontal, FlickerSpacing.large)
                    
                    // Create Account Button
                    VStack(spacing: FlickerSpacing.medium) {
                        FlickerButton(
                            title: viewModel.state == .submitting ? "Creating Account..." : "Create Account",
                            icon: "person.badge.plus",
                            style: .primary,
                            size: .large,
                            isLoading: viewModel.state == .submitting
                        ) {
                            Task {
                                await viewModel.register()
                                if case .authenticated = viewModel.state {
                                    router.pop()
                                }
                            }
                        }
                        
                        // Switch to Login
                        HStack(spacing: FlickerSpacing.xxSmall) {
                            Text("Already have an account?")
                                .font(FlickerTypography.bodySmall)
                                .foregroundStyle(FlickerColors.textSecondary)
                            
                            Button(action: {
                                router.pop()
                            }) {
                                Text("Sign In")
                                    .font(FlickerTypography.bodySmall.weight(.bold))
                                    .foregroundStyle(FlickerColors.brandPrimary)
                            }
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.large)
                    
                    Spacer()
                }
                .padding(.top, FlickerSpacing.medium)
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}
