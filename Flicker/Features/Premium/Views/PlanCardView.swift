import SwiftUI

/// Premium styled plan selection card with cinematic gradients and selection highlights
public struct PlanCardView: View {
    let package: PremiumPackage
    let isSelected: Bool
    let onSelect: () -> Void
    
    public init(
        package: PremiumPackage,
        isSelected: Bool,
        onSelect: @escaping () -> Void
    ) {
        self.package = package
        self.isSelected = isSelected
        self.onSelect = onSelect
    }
    
    public var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                // Header Row with Badge & Radio
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        if let badge = package.badge {
                            Text(badge)
                                .font(.system(size: 10, weight: .black))
                                .foregroundColor(FlickerColors.backgroundPrimary)
                                .padding(.horizontal, FlickerSpacing.xSmall)
                                .padding(.vertical, 3)
                                .background(
                                    package.isPopular
                                        ? LinearGradient(colors: [Color(hex: "F5A623"), Color(hex: "F8E71C")], startPoint: .leading, endPoint: .trailing)
                                        : LinearGradient(colors: [FlickerColors.brandPrimary, FlickerColors.brandSecondary], startPoint: .leading, endPoint: .trailing)
                                )
                                .cornerRadius(FlickerRadius.small)
                        }
                        
                        Text(package.name)
                            .font(FlickerTypography.titleMedium)
                            .fontWeight(.bold)
                            .foregroundColor(FlickerColors.textPrimary)
                    }
                    
                    Spacer()
                    
                    // Selection indicator
                    ZStack {
                        Circle()
                            .stroke(isSelected ? FlickerColors.brandPrimary : FlickerColors.borderSubtle, lineWidth: 2)
                            .frame(width: 22, height: 22)
                        
                        if isSelected {
                            Circle()
                                .fill(FlickerColors.brandPrimary)
                                .frame(width: 12, height: 12)
                        }
                    }
                }
                
                // Pricing
                VStack(alignment: .leading, spacing: 2) {
                    Text(package.priceText)
                        .font(.system(size: 20, weight: .heavy))
                        .foregroundColor(package.tier == .premium4K ? Color(hex: "F5A623") : FlickerColors.textPrimary)
                    
                    if let monthlyEq = package.monthlyEquivalentPrice, package.billingCycle == .yearly {
                        Text("Chỉ tương đương \(monthlyEq)")
                            .font(FlickerTypography.caption)
                            .foregroundColor(FlickerColors.textSecondary)
                    }
                }
                .padding(.vertical, 2)
                
                Divider()
                    .background(FlickerColors.borderSubtle)
                
                // Features
                VStack(alignment: .leading, spacing: FlickerSpacing.xxSmall) {
                    ForEach(package.features, id: \.self) { feature in
                        HStack(alignment: .top, spacing: FlickerSpacing.xSmall) {
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 13))
                                .foregroundColor(package.tier == .premium4K ? Color(hex: "F5A623") : FlickerColors.brandPrimary)
                                .padding(.top, 1)
                            
                            Text(feature)
                                .font(FlickerTypography.caption)
                                .foregroundColor(FlickerColors.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            .padding(FlickerSpacing.medium)
            .background(
                isSelected
                    ? LinearGradient(
                        colors: [
                            FlickerColors.surfaceCard,
                            FlickerColors.surfaceCard.opacity(0.85)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    : LinearGradient(
                        colors: [
                            FlickerColors.surfaceCard.opacity(0.5),
                            FlickerColors.surfaceCard.opacity(0.3)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
            )
            .cornerRadius(FlickerRadius.large)
            .overlay(
                RoundedRectangle(cornerRadius: FlickerRadius.large)
                    .stroke(
                        isSelected
                            ? (package.tier == .premium4K ? Color(hex: "F5A623") : FlickerColors.brandPrimary)
                            : FlickerColors.borderSubtle,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .shadow(
                color: isSelected
                    ? (package.tier == .premium4K ? Color(hex: "F5A623").opacity(0.25) : FlickerColors.brandPrimary.opacity(0.2))
                    : Color.clear,
                radius: 12,
                y: 4
            )
        }
        .buttonStyle(.plain)
    }
}
