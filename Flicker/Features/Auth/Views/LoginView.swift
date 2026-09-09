import SwiftUI

/// Cinematic sign-in screen for Flicker (ROADMAP Phase 10).
public struct LoginView: View {
    @Environment(NavigationRouter.self) private var router
    @State private var viewModel: AuthViewModel
    
    public init(viewModel: AuthViewModel? = nil) {
        _viewModel = State(initialValue: viewModel ?? AuthViewModel())
    }
    
    public var body: some View {
        ZStack {
            // Background
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            // Atmospheric ambient glow
            RadialGradient(
                colors: [FlickerColors.brandPrimary.opacity(0.18), Color.clear],
                center: .top,
                startRadius: 20,
                endRadius: 380
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: FlickerSpacing.xLarge) {
                    // Top Bar Dismiss
                    HStack {
                        Spacer()
                        Button(action: { router.pop() }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundStyle(FlickerColors.textTertiary)
                        }
                        .accessibilityLabel("Close")
                    }
                    .padding(.horizontal, FlickerSpacing.large)
                    
                    // Brand Logo & Header
                    VStack(spacing: FlickerSpacing.small) {
                        HStack(spacing: FlickerSpacing.xxSmall) {
                            Image(systemName: "film.stack.fill")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundStyle(FlickerColors.brandPrimary)
                            
                            Text("FLICKER")
                                .font(FlickerTypography.displayHero)
                                .foregroundStyle(FlickerColors.textPrimary)
                        }
                        
                        Text("Sign in to sync your Watchlist, viewing progress, and personalized recommendations.")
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
                            
                            if viewModel.isPasswordVisible {
                                TextField("Password", text: $viewModel.password)
                                    .font(FlickerTypography.bodyMedium)
                                    .foregroundStyle(FlickerColors.textPrimary)
                            } else {
                                SecureField("Password", text: $viewModel.password)
                                    .font(FlickerTypography.bodyMedium)
                                    .foregroundStyle(FlickerColors.textPrimary)
                            }
                            
                            Button(action: { viewModel.isPasswordVisible.toggle() }) {
                                Image(systemName: viewModel.isPasswordVisible ? "eye.slash.fill" : "eye.fill")
                                    .font(.system(size: 14))
                                    .foregroundStyle(FlickerColors.textTertiary)
                            }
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
                    
                    // Quick-fill Demo Account Button
                    Button(action: {
                        viewModel.fillDemoCredentials()
                    }) {
                        HStack(spacing: FlickerSpacing.xxSmall) {
                            Image(systemName: "bolt.fill")
                                .font(.system(size: 12))
                                .foregroundStyle(FlickerColors.warning)
                            Text("Quick Fill Demo VIP Account")
                                .font(FlickerTypography.caption.weight(.semibold))
                                .foregroundStyle(FlickerColors.textSecondary)
                        }
                        .padding(.horizontal, FlickerSpacing.medium)
                        .padding(.vertical, FlickerSpacing.xSmall)
                        .background(FlickerColors.surfaceCard)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule().stroke(FlickerColors.borderSubtle, lineWidth: 1)
                        )
                    }
                    
                    // Sign In Action Button
                    VStack(spacing: FlickerSpacing.medium) {
                        FlickerButton(
                            title: viewModel.state == .submitting ? "Signing In..." : "Sign In",
                            icon: "arrow.right",
                            style: .primary,
                            size: .large,
                            isLoading: viewModel.state == .submitting
                        ) {
                            Task {
                                await viewModel.login()
                                if case .authenticated = viewModel.state {
                                    router.pop()
                                }
                            }
                        }
                        
                        // Switch to Register
                        HStack(spacing: FlickerSpacing.xxSmall) {
                            Text("Don't have an account?")
                                .font(FlickerTypography.bodySmall)
                                .foregroundStyle(FlickerColors.textSecondary)
                            
                            Button(action: {
                                router.navigate(to: .register)
                            }) {
                                Text("Create one")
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
