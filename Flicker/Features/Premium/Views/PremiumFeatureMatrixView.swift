import SwiftUI

/// Feature matrix comparison table comparing Free vs Standard vs VIP Ultra
public struct PremiumFeatureMatrixView: View {
    public init() {}
    
    private struct FeatureRow: Identifiable {
        let id = UUID()
        let name: String
        let freeValue: String
        let standardValue: String
        let vipValue: String
    }
    
    private let rows: [FeatureRow] = [
        FeatureRow(name: "Độ phân giải", freeValue: "720p HD", standardValue: "1080p FHD", vipValue: "4K Ultra HD"),
        FeatureRow(name: "Chuẩn âm thanh", freeValue: "Stereo", standardValue: "Vòm 5.1", vipValue: "Dolby Atmos"),
        FeatureRow(name: "Tải ngoại tuyến", freeValue: "3 phim", standardValue: "20 phim", vipValue: "Không giới hạn"),
        FeatureRow(name: "Màn hình cùng lúc", freeValue: "1 thiết bị", standardValue: "2 thiết bị", vipValue: "4 thiết bị"),
        FeatureRow(name: "Quảng cáo", freeValue: "Có", standardValue: "Không", vipValue: "Không"),
        FeatureRow(name: "Suất chiếu sớm VIP", freeValue: "✕", standardValue: "✕", vipValue: "Đặc quyền")
    ]
    
    public var body: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.small) {
            Text("BẢNG SO SÁNH QUYỀN LỢI")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(FlickerColors.textTertiary)
                .padding(.horizontal, FlickerSpacing.medium)
            
            VStack(spacing: 0) {
                // Table Header
                HStack(spacing: FlickerSpacing.xSmall) {
                    Text("Tính năng")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(FlickerColors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Text("Miễn phí")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(FlickerColors.textTertiary)
                        .frame(width: 65, alignment: .center)
                    
                    Text("Standard")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(FlickerColors.brandPrimary)
                        .frame(width: 70, alignment: .center)
                    
                    Text("VIP Ultra")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color(hex: "F5A623"))
                        .frame(width: 75, alignment: .center)
                }
                .padding(.horizontal, FlickerSpacing.medium)
                .padding(.vertical, FlickerSpacing.small)
                .background(FlickerColors.surfaceCard.opacity(0.8))
                
                Divider().background(FlickerColors.borderSubtle)
                
                // Rows
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    HStack(spacing: FlickerSpacing.xSmall) {
                        Text(row.name)
                            .font(FlickerTypography.caption)
                            .foregroundColor(FlickerColors.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        
                        Text(row.freeValue)
                            .font(.system(size: 11))
                            .foregroundColor(FlickerColors.textTertiary)
                            .frame(width: 65, alignment: .center)
                        
                        Text(row.standardValue)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(FlickerColors.textSecondary)
                            .frame(width: 70, alignment: .center)
                        
                        Text(row.vipValue)
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(Color(hex: "F5A623"))
                            .frame(width: 75, alignment: .center)
                    }
                    .padding(.horizontal, FlickerSpacing.medium)
                    .padding(.vertical, FlickerSpacing.xSmall)
                    .background(index % 2 == 0 ? Color.clear : FlickerColors.surfaceCard.opacity(0.3))
                    
                    if index < rows.count - 1 {
                        Divider().background(FlickerColors.divider.opacity(0.5))
                    }
                }
            }
            .background(FlickerColors.surfaceCard.opacity(0.4))
            .cornerRadius(FlickerRadius.medium)
            .overlay(
                RoundedRectangle(cornerRadius: FlickerRadius.medium)
                    .stroke(FlickerColors.borderSubtle, lineWidth: 1)
            )
            .padding(.horizontal, FlickerSpacing.medium)
        }
    }
}
