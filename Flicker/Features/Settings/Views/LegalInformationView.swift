import SwiftUI

/// Screen presenting Terms of Service, Privacy Policy, and Support information for App Store compliance (ROADMAP Phase 21).
public struct LegalInformationView: View {
    @State private var selectedTab: LegalTab
    private let config = AppConfiguration.shared
    
    public init(initialTab: LegalTab = .privacy) {
        _selectedTab = State(initialValue: initialTab)
    }
    
    public var body: some View {
        ZStack {
            FlickerColors.backgroundPrimary.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Segmented Picker
                Picker("Legal Information", selection: $selectedTab) {
                    ForEach(LegalTab.allCases) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, FlickerSpacing.large)
                .padding(.vertical, FlickerSpacing.medium)
                
                // Content Tab
                ScrollView {
                    VStack(alignment: .leading, spacing: FlickerSpacing.large) {
                        switch selectedTab {
                        case .privacy:
                            privacyPolicyContent
                        case .terms:
                            termsOfUseContent
                        case .support:
                            supportContent
                        case .about:
                            aboutContent
                        }
                    }
                    .padding(.horizontal, FlickerSpacing.large)
                    .padding(.bottom, FlickerSpacing.xxxLarge)
                }
            }
        }
        .navigationTitle(selectedTab.rawValue)
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Privacy Policy
    private var privacyPolicyContent: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
            headerBadge("Chính Sách Bảo Mật", icon: "hand.raised.fill", color: Color.green)
            
            sectionCard(title: "1. Cam Kết Bảo Vệ Quyền Riêng Tư") {
                Text("Flicker đặt sự tôn trọng và bảo vệ dữ liệu cá nhân của người dùng lên hàng đầu. Ứng dụng hoạt động theo nguyên tắc **Privacy-First**, lưu trữ dữ liệu hoàn toàn trên thiết bị (On-Device Storage) và không thu thập bất kỳ dữ liệu nhạy cảm nào.")
                    .font(FlickerTypography.bodyMedium)
                    .foregroundStyle(FlickerColors.textSecondary)
            }
            
            sectionCard(title: "2. Dữ Liệu Được Thu Thập") {
                VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                    bulletPoint(title: "Dữ liệu xem phim:", description: "Lịch sử xem phim, danh sách tiếp tục xem (Continue Watching) và Watchlist được lưu cục bộ trên máy bạn.")
                    bulletPoint(title: "Phân tích sản phẩm phi nhạy cảm:", description: "Ghi nhận sự kiện ẩn danh (mở phim, tìm kiếm, phát phim) nhằm tối ưu trải nghiệm và gợi ý phim phù hợp.")
                    bulletPoint(title: "Không thu thập:", description: "Flicker tuyệt đối KHÔNG lưu trữ mật khẩu thẻ, số điện thoại, định vị GPS hay bán dữ liệu cho bên thứ ba.")
                }
            }
            
            sectionCard(title: "3. Quyền Kiểm Soát Dữ Liệu Của Bạn") {
                Text("Bạn có toàn quyền kiểm soát và xóa sạch toàn bộ lịch sử phân tích cũng như tiến trình xem phim bất kỳ lúc nào trong phần **Thống Kê Sử Dụng & Quyền Riêng Tư** hoặc Cài đặt tài khoản.")
                    .font(FlickerTypography.bodyMedium)
                    .foregroundStyle(FlickerColors.textSecondary)
            }
        }
    }
    
    // MARK: - Terms of Use
    private var termsOfUseContent: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
            headerBadge("Điều Khoản Dịch Vụ & EULA", icon: "doc.text.fill", color: FlickerColors.brandPrimary)
            
            sectionCard(title: "1. Chấp Thuận Điều Khoản") {
                Text("Bằng việc tải về hoặc sử dụng ứng dụng Flicker, bạn đồng ý tuân thủ các Điều khoản Dịch vụ này cùng Tiêu chuẩn Cấp phép Ứng dụng Tiêu chuẩn của Apple (Standard Apple EULA).")
                    .font(FlickerTypography.bodyMedium)
                    .foregroundStyle(FlickerColors.textSecondary)
            }
            
            sectionCard(title: "2. Bản Quyền & Nội Dung Phát Sóng") {
                Text("Tất cả hình ảnh, trailer, siêu dữ liệu phim và nội dung đa phương tiện hiển thị trong ứng dụng thuộc sở hữu của các nhà phát hành tương ứng. Flicker chỉ phân phối các nội dung được ủy quyền và tuân thủ các giới hạn kỹ thuật DRM.")
                    .font(FlickerTypography.bodyMedium)
                    .foregroundStyle(FlickerColors.textSecondary)
            }
            
            sectionCard(title: "3. Gói Thuê Bao VIP & Tự Động Gia Hạn") {
                VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                    bulletPoint(title: "Thanh toán:", description: "Khoản phí sẽ được tính vào tài khoản Apple ID của bạn khi xác nhận mua hàng.")
                    bulletPoint(title: "Tự động gia hạn:", description: "Gói thuê bao sẽ tự động gia hạn trừ khi bạn tắt tính năng tự động gia hạn ít nhất 24 giờ trước khi chu kỳ hiện tại kết thúc.")
                    bulletPoint(title: "Quản lý & Hủy:", description: "Bạn có thể quản lý hoặc hủy gói cước bất kỳ lúc nào trong phần Cài đặt Tài khoản Apple ID trên thiết bị của mình.")
                }
            }
        }
    }
    
    // MARK: - Support Content
    private var supportContent: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
            headerBadge("Trung Tâm Hỗ Trợ Khách Hàng", icon: "questionmark.circle.fill", color: Color.blue)
            
            sectionCard(title: "Liên Hệ Đội Ngũ Kỹ Thuật") {
                VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                    Text("Nếu bạn gặp sự cố phát video, lỗi giao dịch hoặc cần giải đáp thắc mắc:")
                        .font(FlickerTypography.bodyMedium)
                        .foregroundStyle(FlickerColors.textSecondary)
                    
                    HStack {
                        Image(systemName: "envelope.fill")
                            .foregroundStyle(FlickerColors.brandPrimary)
                        Text("support@flickerapp.com")
                            .font(FlickerTypography.bodyMedium.weight(.semibold))
                            .foregroundStyle(FlickerColors.textPrimary)
                    }
                    .padding(.vertical, FlickerSpacing.xxSmall)
                    
                    Text("Thời gian phản hồi thông thường: Trong vòng 24 giờ làm việc.")
                        .font(FlickerTypography.caption)
                        .foregroundStyle(FlickerColors.textTertiary)
                }
            }
            
            sectionCard(title: "Các Câu Hỏi Thường Gặp (FAQ)") {
                VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
                    faqItem(
                        question: "Làm thế nào để tải phim xem ngoại tuyến?",
                        answer: "Mở chi tiết bất kỳ bộ phim nào, nhấn vào biểu tượng Tải về và chọn chất lượng (720p, 1080p, hoặc 4K UHD cho thành viên VIP)."
                    )
                    Divider().background(FlickerColors.divider)
                    faqItem(
                        question: "Tôi có thể khôi phục gói thuê bao trên thiết bị mới không?",
                        answer: "Có. Chỉ cần đăng nhập cùng Apple ID và nhấn 'Khôi phục giao dịch' trong màn hình Gói VIP."
                    )
                }
            }
        }
    }
    
    // MARK: - About Content
    private var aboutContent: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.medium) {
            headerBadge("Về Ứng Dụng Flicker", icon: "film.stack.fill", color: FlickerColors.brandGlow)
            
            sectionCard(title: "Thông Tin Ứng Dụng") {
                VStack(spacing: FlickerSpacing.small) {
                    infoRow(label: "Tên ứng dụng", value: config.appName)
                    Divider().background(FlickerColors.divider)
                    infoRow(label: "Phiên bản", value: "\(config.appVersion) (Build \(config.buildNumber))")
                    Divider().background(FlickerColors.divider)
                    infoRow(label: "Định danh gói", value: config.bundleIdentifier)
                    Divider().background(FlickerColors.divider)
                    infoRow(label: "Công nghệ cốt lõi", value: "SwiftUI, Swift Concurrency, AVKit")
                }
            }
            
            sectionCard(title: "Sứ Mệnh Của Flicker") {
                Text("Flicker được thiết kế để mang lại trải nghiệm xem phim điện ảnh đỉnh cao, mượt mà, riêng tư và chuẩn mực nhất trên nền tảng iOS.")
                    .font(FlickerTypography.bodyMedium)
                    .foregroundStyle(FlickerColors.textSecondary)
            }
        }
    }
    
    // MARK: - Reusable UI Helpers
    private func headerBadge(_ title: String, icon: String, color: Color) -> some View {
        HStack(spacing: FlickerSpacing.small) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(color)
            Text(title)
                .font(FlickerTypography.titleMedium)
                .foregroundStyle(FlickerColors.textPrimary)
        }
        .padding(.vertical, FlickerSpacing.xSmall)
    }
    
    private func sectionCard<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.small) {
            Text(title)
                .font(FlickerTypography.titleSmall)
                .foregroundStyle(FlickerColors.textPrimary)
            
            content()
        }
        .padding(FlickerSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FlickerColors.surfaceCard)
        .cornerRadius(FlickerRadius.medium)
        .overlay(
            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
        )
    }
    
    private func bulletPoint(title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: FlickerSpacing.small) {
            Circle()
                .fill(FlickerColors.brandPrimary)
                .frame(width: 6, height: 6)
                .offset(y: 6)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(FlickerTypography.bodyMedium.weight(.semibold))
                    .foregroundStyle(FlickerColors.textPrimary)
                Text(description)
                    .font(FlickerTypography.bodyMedium)
                    .foregroundStyle(FlickerColors.textSecondary)
            }
        }
    }
    
    private func faqItem(question: String, answer: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(question)
                .font(FlickerTypography.bodyMedium.weight(.semibold))
                .foregroundStyle(FlickerColors.textPrimary)
            Text(answer)
                .font(FlickerTypography.caption)
                .foregroundStyle(FlickerColors.textSecondary)
        }
    }
    
    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(FlickerTypography.bodyMedium)
                .foregroundStyle(FlickerColors.textSecondary)
            Spacer()
            Text(value)
                .font(FlickerTypography.bodyMedium.weight(.semibold))
                .foregroundStyle(FlickerColors.textPrimary)
        }
    }
}
