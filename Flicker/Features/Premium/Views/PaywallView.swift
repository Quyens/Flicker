import SwiftUI

/// Fullscreen cinematic Paywall sheet displaying subscription plans and checkout CTA
public struct PaywallView: View {
    @State private var viewModel = PremiumPaywallViewModel()
    @Environment(\.dismiss) private var dismiss
    
    @State private var alertMessage: String?
    @State private var showAlert: Bool = false
    @State private var selectedLegalTab: LegalTab? = nil
    
    public init() {}
    
    public var body: some View {
        ZStack {
            // Dark base background with warm glow
            FlickerColors.backgroundPrimary
                .ignoresSafeArea()
            
            // Atmospheric background glow
            Circle()
                .fill(Color(hex: "F5A623").opacity(0.12))
                .frame(width: 320, height: 320)
                .blur(radius: 80)
                .offset(y: -220)
            
            VStack(spacing: 0) {
                // Top Close Bar
                topBar
                
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: FlickerSpacing.large) {
                        // Hero Header with Crown
                        heroHeader
                        
                        // Billing Cycle Selector (Monthly / Yearly)
                        billingCyclePicker
                        
                        // Plan Cards
                        VStack(spacing: FlickerSpacing.medium) {
                            ForEach(viewModel.currentCyclePackages) { package in
                                PlanCardView(
                                    package: package,
                                    isSelected: viewModel.selectedPackage?.id == package.id,
                                    onSelect: {
                                        viewModel.selectPackage(package)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, FlickerSpacing.medium)
                        
                        // Feature Matrix Comparison
                        PremiumFeatureMatrixView()
                        
                        // Security & Guarantee Note
                        HStack(spacing: FlickerSpacing.small) {
                            Image(systemName: "lock.shield.fill")
                                .foregroundColor(FlickerColors.textTertiary)
                                .font(.system(size: 14))
                            
                            Text("Bảo mật qua Apple StoreKit • Tự động gia hạn • Hủy bất kỳ lúc nào trong Cài đặt")
                                .font(.system(size: 11))
                                .foregroundColor(FlickerColors.textTertiary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.horizontal, FlickerSpacing.large)
                        
                        Spacer(minLength: 100)
                    }
                }
            }
            
            // Floating Bottom Checkout CTA Bar
            VStack {
                Spacer()
                bottomCTABar
            }
        }
        .task {
            await viewModel.loadData()
        }
        .onChange(of: viewModel.state) { _, newState in
            switch newState {
            case .success(let message):
                alertMessage = message
                showAlert = true
            case .error(let message):
                alertMessage = message
                showAlert = true
            default:
                break
            }
        }
        .alert("Thông báo", isPresented: $showAlert) {
            Button("Đồng ý") {
                if case .success = viewModel.state {
                    dismiss()
                }
            }
        } message: {
            Text(alertMessage ?? "")
        }
        .sheet(item: $selectedLegalTab) { tab in
            NavigationStack {
                LegalInformationView(initialTab: tab)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Đóng") {
                                selectedLegalTab = nil
                            }
                            .foregroundColor(FlickerColors.brandPrimary)
                        }
                    }
            }
        }
    }
    
    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            Spacer()
            Button(action: { dismiss() }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 26))
                    .foregroundColor(FlickerColors.textSecondary.opacity(0.8))
            }
        }
        .padding(.horizontal, FlickerSpacing.medium)
        .padding(.top, FlickerSpacing.small)
    }
    
    // MARK: - Hero Header
    private var heroHeader: some View {
        VStack(spacing: FlickerSpacing.small) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "F5A623").opacity(0.25), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 72, height: 72)
                
                Image(systemName: "crown.fill")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "F5A623"), Color(hex: "F8E71C")],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            
            Text("Nâng Tầm Điện Ảnh")
                .font(FlickerTypography.displayHero)
                .fontWeight(.heavy)
                .foregroundColor(FlickerColors.textPrimary)
            
            Text("Mở khóa trải nghiệm xem phim chuẩn rạp với chất lượng 4K Ultra HD, âm thanh vòm Dolby Atmos và tải phim không giới hạn.")
                .font(FlickerTypography.bodySmall)
                .foregroundColor(FlickerColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, FlickerSpacing.large)
        }
    }
    
    // MARK: - Billing Cycle Picker
    private var billingCyclePicker: some View {
        HStack(spacing: 0) {
            Button(action: { viewModel.switchBillingCycle(to: .monthly) }) {
                Text("Hàng Tháng")
                    .font(FlickerTypography.caption)
                    .fontWeight(.bold)
                    .foregroundColor(viewModel.selectedBillingCycle == .monthly ? FlickerColors.textPrimary : FlickerColors.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, FlickerSpacing.small)
                    .background(viewModel.selectedBillingCycle == .monthly ? FlickerColors.surfaceCard : Color.clear)
                    .cornerRadius(FlickerRadius.small)
            }
            
            Button(action: { viewModel.switchBillingCycle(to: .yearly) }) {
                HStack(spacing: 4) {
                    Text("Hàng Năm")
                        .font(FlickerTypography.caption)
                        .fontWeight(.bold)
                    
                    Text("-20%")
                        .font(.system(size: 9, weight: .black))
                        .foregroundColor(FlickerColors.backgroundPrimary)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Color(hex: "F5A623"))
                        .cornerRadius(3)
                }
                .foregroundColor(viewModel.selectedBillingCycle == .yearly ? FlickerColors.textPrimary : FlickerColors.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, FlickerSpacing.small)
                .background(viewModel.selectedBillingCycle == .yearly ? FlickerColors.surfaceCard : Color.clear)
                .cornerRadius(FlickerRadius.small)
            }
        }
        .padding(4)
        .background(FlickerColors.surfaceCard.opacity(0.5))
        .cornerRadius(FlickerRadius.medium)
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
        .padding(.horizontal, FlickerSpacing.medium)
    }
    
    // MARK: - Bottom CTA Bar
    private var bottomCTABar: some View {
        VStack(spacing: FlickerSpacing.xSmall) {
            Button(action: {
                Task {
                    await viewModel.purchaseSelectedPackage()
                }
            }) {
                HStack(spacing: FlickerSpacing.small) {
                    if case .purchasing = viewModel.state {
                        ProgressView()
                            .tint(FlickerColors.backgroundPrimary)
                    }
                    
                    Text(
                        viewModel.selectedPackage?.tier == .premium4K
                            ? "Kích Hoạt Gói Flicker VIP Ultra"
                            : "Đăng Ký Gói \(viewModel.selectedPackage?.name ?? "")"
                    )
                    .font(FlickerTypography.titleSmall)
                    .fontWeight(.bold)
                    .foregroundColor(FlickerColors.backgroundPrimary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, FlickerSpacing.medium)
                .background(
                    LinearGradient(
                        colors: [Color(hex: "F5A623"), Color(hex: "F8E71C")],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(FlickerRadius.full)
                .shadow(color: Color(hex: "F5A623").opacity(0.35), radius: 12, y: 4)
            }
            .disabled(viewModel.selectedPackage == nil)
            
            // Restore Purchases Button
            Button(action: {
                Task {
                    await viewModel.restorePurchases()
                }
            }) {
                HStack(spacing: 4) {
                    if case .restoring = viewModel.state {
                        ProgressView().tint(FlickerColors.textTertiary)
                    }
                    Text("Khôi phục giao dịch mua")
                        .font(FlickerTypography.caption)
                        .foregroundColor(FlickerColors.textTertiary)
                        .underline()
                }
            }
            .padding(.top, 2)
            
            // App Store Subscription Legal Links
            HStack(spacing: FlickerSpacing.medium) {
                Button("Điều khoản dịch vụ") {
                    selectedLegalTab = .terms
                }
                .font(FlickerTypography.caption)
                .foregroundColor(FlickerColors.textTertiary)
                
                Text("•")
                    .font(FlickerTypography.caption)
                    .foregroundColor(FlickerColors.textTertiary)
                
                Button("Chính sách bảo mật") {
                    selectedLegalTab = .privacy
                }
                .font(FlickerTypography.caption)
                .foregroundColor(FlickerColors.textTertiary)
            }
            .padding(.top, 2)
        }
        .padding(.horizontal, FlickerSpacing.large)
        .padding(.top, FlickerSpacing.small)
        .padding(.bottom, FlickerSpacing.medium)
        .background(
            LinearGradient(
                colors: [
                    FlickerColors.backgroundPrimary.opacity(0.0),
                    FlickerColors.backgroundPrimary.opacity(0.95),
                    FlickerColors.backgroundPrimary
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea(edges: .bottom)
        )
    }
}
