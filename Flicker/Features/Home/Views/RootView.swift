import SwiftUI

/// Flicker Root/Home initial view showcasing the Foundation and Design Tokens.
public struct RootView: View {
    @Environment(NavigationRouter.self) private var router
    
    public init() {}
    
    public var body: some View {
        ZStack {
            // Background
            FlickerColors.backgroundPrimary
                .ignoresSafeArea()
            
            // Subtle ambient cinematic glow in upper corner
            RadialGradient(
                gradient: Gradient(colors: [
                    FlickerColors.brandPrimary.opacity(0.18),
                    Color.clear
                ]),
                center: .topLeading,
                startRadius: 20,
                endRadius: 350
            )
            .ignoresSafeArea()
            
            VStack(spacing: FlickerSpacing.xLarge) {
                Spacer()
                
                // Brand Logo & Wordmark
                VStack(spacing: FlickerSpacing.small) {
                    HStack(spacing: FlickerSpacing.xxSmall) {
                        Image(systemName: "film.stack.fill")
                            .font(.system(size: 38, weight: .bold))
                            .foregroundStyle(FlickerColors.brandPrimary)
                        
                        Text("FLICKER")
                            .font(FlickerTypography.displayHero)
                            .foregroundStyle(FlickerColors.textPrimary)
                    }
                    
                    Text("Cinematic Streaming Experience")
                        .font(FlickerTypography.bodyMedium)
                        .foregroundStyle(FlickerColors.textSecondary)
                }
                
                // Foundation Status Card
                VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
                    HStack {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(FlickerColors.success)
                        Text("Phase 0 — Foundation Active")
                            .font(FlickerTypography.titleSmall)
                            .foregroundStyle(FlickerColors.textPrimary)
                        Spacer()
                        Text("iOS 17+")
                            .font(FlickerTypography.badge)
                            .padding(.horizontal, FlickerSpacing.xSmall)
                            .padding(.vertical, FlickerSpacing.xxSmall)
                            .background(FlickerColors.surfaceGlass)
                            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.small))
                            .foregroundStyle(FlickerColors.textSecondary)
                    }
                    
                    Divider()
                        .background(FlickerColors.divider)
                    
                    VStack(alignment: .leading, spacing: FlickerSpacing.xSmall) {
                        statusRow(icon: "cube.transparent", text: "Clean Architecture Setup")
                        statusRow(icon: "arrow.triangle.branch", text: "Typed Navigation Router")
                        statusRow(icon: "slider.horizontal.3", text: "Central Dependency Container")
                        statusRow(icon: "paintpalette.fill", text: "Cinematic Dark Design System")
                        statusRow(icon: "text.alignleft", text: "Structured os.Logger Ready")
                    }
                }
                .padding(FlickerSpacing.large)
                .background(FlickerColors.surfaceCard)
                .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.large))
                .overlay(
                    RoundedRectangle(cornerRadius: FlickerRadius.large)
                        .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                )
                .padding(.horizontal, FlickerSpacing.large)
                
                // Sample Navigation Test Button
                Button(action: {
                    router.navigate(to: .movieDetail(id: "preview-init"))
                }) {
                    HStack {
                        Image(systemName: "play.fill")
                        Text("Test Navigation Route")
                            .font(FlickerTypography.titleSmall)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, FlickerSpacing.medium)
                    .background(FlickerColors.brandPrimary)
                    .foregroundStyle(FlickerColors.textPrimary)
                    .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                }
                .padding(.horizontal, FlickerSpacing.large)
                
                Spacer()
            }
        }
        .navigationDestination(for: AppRoute.self) { route in
            destinationView(for: route)
        }
    }
    
    @ViewBuilder
    private func statusRow(icon: String, text: String) -> some View {
        HStack(spacing: FlickerSpacing.small) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundStyle(FlickerColors.brandPrimary)
                .frame(width: 18)
            Text(text)
                .font(FlickerTypography.bodySmall)
                .foregroundStyle(FlickerColors.textSecondary)
        }
    }
    
    @ViewBuilder
    private func destinationView(for route: AppRoute) -> some View {
        ZStack {
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            VStack(spacing: FlickerSpacing.medium) {
                Text("Route Destination")
                    .font(FlickerTypography.titleMedium)
                    .foregroundStyle(FlickerColors.textPrimary)
                
                Text(route.id)
                    .font(FlickerTypography.caption)
                    .foregroundStyle(FlickerColors.textSecondary)
                
                Button("Back") {
                    router.pop()
                }
                .padding(.horizontal, FlickerSpacing.large)
                .padding(.vertical, FlickerSpacing.small)
                .background(FlickerColors.surfaceGlass)
                .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.small))
                .foregroundStyle(FlickerColors.textPrimary)
            }
        }
    }
}

#Preview {
    RootView()
        .environment(NavigationRouter())
}
