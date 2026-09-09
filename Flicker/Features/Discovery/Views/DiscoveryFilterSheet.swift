import SwiftUI

/// Advanced multi-criteria filter sheet for the movie discovery screen.
public struct DiscoveryFilterSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    let initialFilter: DiscoveryFilter
    let availableGenres: [Genre]
    let onApply: (DiscoveryFilter) -> Void
    
    @State private var workingFilter: DiscoveryFilter
    
    public init(
        initialFilter: DiscoveryFilter,
        availableGenres: [Genre],
        onApply: @escaping (DiscoveryFilter) -> Void
    ) {
        self.initialFilter = initialFilter
        self.availableGenres = availableGenres
        self.onApply = onApply
        self._workingFilter = State(initialValue: initialFilter)
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: FlickerSpacing.large) {
                    // 1. Sort Option Section
                    sectionHeader(title: "Sort By", icon: "arrow.up.arrow.down")
                    sortPicker
                    
                    Divider().background(FlickerColors.divider)
                    
                    // 2. Genre Section
                    sectionHeader(title: "Genre", icon: "film")
                    genreChipsGrid
                    
                    Divider().background(FlickerColors.divider)
                    
                    // 3. Country Section
                    sectionHeader(title: "Country of Origin", icon: "globe")
                    countryChipsGrid
                    
                    Divider().background(FlickerColors.divider)
                    
                    // 4. Release Year Section
                    sectionHeader(title: "Release Year", icon: "calendar")
                    yearChipsGrid
                }
                .padding(FlickerSpacing.medium)
            }
            .background(FlickerColors.backgroundPrimary.ignoresSafeArea())
            .navigationTitle("Filter & Sort")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(FlickerColors.textSecondary)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("Apply") {
                        onApply(workingFilter)
                        dismiss()
                    }
                    .font(FlickerTypography.bodyMedium.weight(.bold))
                    .foregroundColor(FlickerColors.brandPrimary)
                }
            }
            .safeAreaInset(edge: .bottom) {
                bottomBar
            }
        }
        .presentationDetents([.fraction(0.85), .large])
        .presentationDragIndicator(.visible)
    }
    
    // MARK: - Subviews
    
    private func sectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(FlickerColors.brandPrimary)
                .font(.system(size: 14, weight: .bold))
            Text(title)
                .font(FlickerTypography.titleSmall)
                .foregroundColor(FlickerColors.textPrimary)
        }
    }
    
    private var sortPicker: some View {
        VStack(spacing: 8) {
            ForEach(DiscoverySortOption.allCases) { option in
                Button {
                    workingFilter.sortOption = option
                } label: {
                    HStack {
                        Text(option.rawValue)
                            .font(FlickerTypography.bodyMedium)
                            .foregroundColor(workingFilter.sortOption == option ? .white : FlickerColors.textSecondary)
                        Spacer()
                        if workingFilter.sortOption == option {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(FlickerColors.brandPrimary)
                        } else {
                            Image(systemName: "circle")
                                .foregroundColor(FlickerColors.borderSubtle)
                        }
                    }
                    .padding(FlickerSpacing.small)
                    .background(
                        workingFilter.sortOption == option
                        ? FlickerColors.brandPrimary.opacity(0.12)
                        : FlickerColors.surfaceCard
                    )
                    .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.small))
                }
                .buttonStyle(.plain)
            }
        }
    }
    
    private var genreChipsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 95), spacing: 8)], spacing: 8) {
            // "All" pill
            chipButton(
                title: "All Genres",
                isSelected: workingFilter.genre == nil
            ) {
                workingFilter.genre = nil
            }
            
            ForEach(availableGenres) { genre in
                chipButton(
                    title: genre.name,
                    isSelected: workingFilter.genre?.id == genre.id
                ) {
                    if workingFilter.genre?.id == genre.id {
                        workingFilter.genre = nil
                    } else {
                        workingFilter.genre = genre
                    }
                }
            }
        }
    }
    
    private var countryChipsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 110), spacing: 8)], spacing: 8) {
            chipButton(
                title: "All Countries",
                isSelected: workingFilter.country == nil
            ) {
                workingFilter.country = nil
            }
            
            ForEach(DiscoveryFilter.availableCountries, id: \.self) { country in
                chipButton(
                    title: country,
                    isSelected: workingFilter.country == country
                ) {
                    if workingFilter.country == country {
                        workingFilter.country = nil
                    } else {
                        workingFilter.country = country
                    }
                }
            }
        }
    }
    
    private var yearChipsGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 75), spacing: 8)], spacing: 8) {
            chipButton(
                title: "All Years",
                isSelected: workingFilter.year == nil
            ) {
                workingFilter.year = nil
            }
            
            ForEach(DiscoveryFilter.availableYears, id: \.self) { year in
                chipButton(
                    title: year,
                    isSelected: workingFilter.year == year
                ) {
                    if workingFilter.year == year {
                        workingFilter.year = nil
                    } else {
                        workingFilter.year = year
                    }
                }
            }
        }
    }
    
    private func chipButton(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(FlickerTypography.caption)
                .foregroundColor(isSelected ? .white : FlickerColors.textSecondary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .padding(.horizontal, 6)
                .background(
                    isSelected
                    ? FlickerColors.brandPrimary
                    : FlickerColors.surfaceCard
                )
                .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.small))
                .overlay(
                    RoundedRectangle(cornerRadius: FlickerRadius.small)
                        .stroke(
                            isSelected ? Color.clear : FlickerColors.borderSubtle,
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(.plain)
    }
    
    private var bottomBar: some View {
        HStack(spacing: FlickerSpacing.medium) {
            Button("Reset All") {
                workingFilter = DiscoveryFilter(category: workingFilter.category)
            }
            .font(FlickerTypography.bodyMedium)
            .foregroundColor(FlickerColors.textSecondary)
            
            Spacer()
            
            Button {
                onApply(workingFilter)
                dismiss()
            } label: {
                HStack {
                    Text("Apply Filters")
                    if workingFilter.activeFilterCount > 0 {
                        Text("(\(workingFilter.activeFilterCount))")
                            .font(FlickerTypography.caption.weight(.bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.white.opacity(0.25))
                            .clipShape(Capsule())
                    }
                }
                .font(FlickerTypography.bodyMedium.weight(.bold))
                .foregroundColor(.white)
                .padding(.horizontal, FlickerSpacing.large)
                .padding(.vertical, 12)
                .background(
                    LinearGradient(
                        colors: [FlickerColors.brandPrimary, FlickerColors.brandGlow],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
            }
        }
        .padding(.horizontal, FlickerSpacing.medium)
        .padding(.vertical, FlickerSpacing.small)
        .background(FlickerColors.backgroundSecondary.ignoresSafeArea(edges: .bottom))
    }
}
