import SwiftUI

/// Cinematic search bar allowing natural language queries, mood prompts, and quick chips
public struct SmartQueryBarView: View {
    @Binding var queryText: String
    let quickPrompts: [String]
    let onSearch: (String) -> Void
    let onClear: () -> Void
    
    @FocusState private var isFocused: Bool
    
    public init(
        queryText: Binding<String>,
        quickPrompts: [String],
        onSearch: @escaping (String) -> Void,
        onClear: @escaping () -> Void
    ) {
        self._queryText = queryText
        self.quickPrompts = quickPrompts
        self.onSearch = onSearch
        self.onClear = onClear
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: FlickerSpacing.small) {
            // Main Input Field
            HStack(spacing: FlickerSpacing.small) {
                Image(systemName: "wand.and.stars")
                    .foregroundColor(FlickerColors.brandPrimary)
                    .font(.system(size: 18, weight: .semibold))
                
                TextField(
                    "Thử: 'Phim kịch tính ngắn', 'Giống Interstellar'...",
                    text: $queryText
                )
                .foregroundColor(FlickerColors.textPrimary)
                .font(FlickerTypography.bodyMedium)
                .textInputAutocapitalization(.never)
                .disableAutocorrection(true)
                .focused($isFocused)
                .onSubmit {
                    onSearch(queryText)
                }
                
                if !queryText.isEmpty {
                    Button(action: {
                        queryText = ""
                        onClear()
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(FlickerColors.textTertiary)
                            .font(.system(size: 16))
                    }
                }
                
                Button(action: {
                    isFocused = false
                    onSearch(queryText)
                }) {
                    Text("Tìm")
                        .font(FlickerTypography.caption)
                        .fontWeight(.bold)
                        .foregroundColor(FlickerColors.textPrimary)
                        .padding(.horizontal, FlickerSpacing.small)
                        .padding(.vertical, FlickerSpacing.xxSmall)
                        .background(FlickerColors.brandPrimary)
                        .cornerRadius(FlickerRadius.small)
                }
            }
            .padding(.horizontal, FlickerSpacing.medium)
            .padding(.vertical, FlickerSpacing.small)
            .background(FlickerColors.surfaceCard)
            .cornerRadius(FlickerRadius.medium)
            .overlay(
                RoundedRectangle(cornerRadius: FlickerRadius.medium)
                    .stroke(
                        isFocused ? FlickerColors.brandPrimary : FlickerColors.borderSubtle,
                        lineWidth: 1
                    )
            )
            
            // Quick Prompt Chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: FlickerSpacing.xSmall) {
                    ForEach(quickPrompts, id: \.self) { prompt in
                        Button(action: {
                            // Extract actual search term without emoji
                            let cleanPrompt = prompt.split(separator: " ").dropFirst().joined(separator: " ")
                            queryText = cleanPrompt
                            isFocused = false
                            onSearch(cleanPrompt)
                        }) {
                            Text(prompt)
                                .font(FlickerTypography.caption)
                                .foregroundColor(FlickerColors.textSecondary)
                                .padding(.horizontal, FlickerSpacing.small)
                                .padding(.vertical, FlickerSpacing.xxSmall)
                                .background(FlickerColors.surfaceCard.opacity(0.8))
                                .cornerRadius(FlickerRadius.full)
                                .overlay(
                                    RoundedRectangle(cornerRadius: FlickerRadius.full)
                                        .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                                )
                        }
                    }
                }
                .padding(.horizontal, FlickerSpacing.xxSmall)
            }
        }
    }
}
