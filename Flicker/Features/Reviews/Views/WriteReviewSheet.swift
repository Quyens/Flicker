import SwiftUI

/// Bottom sheet allowing users to write or edit a movie review with interactive star rating.
public struct WriteReviewSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    let movieTitle: String
    let existingReview: Review?
    let onSave: (Double, String, String, Bool) async throws -> Void
    
    @State private var rating: Double
    @State private var title: String
    @State private var content: String
    @State private var containsSpoilers: Bool
    @State private var isSubmitting: Bool = false
    @State private var errorMessage: String? = nil
    
    public init(
        movieTitle: String,
        existingReview: Review? = nil,
        onSave: @escaping (Double, String, String, Bool) async throws -> Void
    ) {
        self.movieTitle = movieTitle
        self.existingReview = existingReview
        self.onSave = onSave
        self._rating = State(initialValue: existingReview?.rating ?? 5.0)
        self._title = State(initialValue: existingReview?.title ?? "")
        self._content = State(initialValue: existingReview?.content ?? "")
        self._containsSpoilers = State(initialValue: existingReview?.containsSpoilers ?? false)
    }
    
    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: FlickerSpacing.large) {
                    // Movie title headline
                    VStack(spacing: 4) {
                        Text(existingReview == nil ? "Rate & Review" : "Edit Review")
                            .font(FlickerTypography.titleMedium)
                            .foregroundColor(FlickerColors.textPrimary)
                        Text(movieTitle)
                            .font(FlickerTypography.bodyMedium)
                            .foregroundColor(FlickerColors.textSecondary)
                    }
                    .padding(.top, FlickerSpacing.small)
                    
                    // Interactive Star Rating
                    interactiveStarsView
                    
                    // Title field
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Headline")
                            .font(FlickerTypography.caption.weight(.bold))
                            .foregroundColor(FlickerColors.textSecondary)
                        
                        TextField("e.g. A towering cinematic masterpiece", text: $title)
                            .font(FlickerTypography.bodyMedium)
                            .foregroundColor(FlickerColors.textPrimary)
                            .padding(FlickerSpacing.medium)
                            .background(FlickerColors.surfaceCard)
                            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                            .overlay(
                                RoundedRectangle(cornerRadius: FlickerRadius.medium)
                                    .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                            )
                    }
                    
                    // Content text editor
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Detailed Review")
                            .font(FlickerTypography.caption.weight(.bold))
                            .foregroundColor(FlickerColors.textSecondary)
                        
                        ZStack(alignment: .topLeading) {
                            if content.isEmpty {
                                Text("What did you think of the direction, actors, visual style, and story?")
                                    .font(FlickerTypography.bodySmall)
                                    .foregroundColor(FlickerColors.textTertiary)
                                    .padding(.horizontal, FlickerSpacing.medium)
                                    .padding(.vertical, 14)
                            }
                            
                            TextEditor(text: $content)
                                .font(FlickerTypography.bodyMedium)
                                .foregroundColor(FlickerColors.textPrimary)
                                .scrollContentBackground(.hidden)
                                .frame(minHeight: 130)
                                .padding(FlickerSpacing.small)
                        }
                        .background(FlickerColors.surfaceCard)
                        .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                        .overlay(
                            RoundedRectangle(cornerRadius: FlickerRadius.medium)
                                .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                        )
                    }
                    
                    // Spoiler Warning Toggle
                    Toggle(isOn: $containsSpoilers) {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(FlickerColors.warning)
                                .font(.system(size: 14))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Contains Spoilers")
                                    .font(FlickerTypography.bodySmall.weight(.semibold))
                                    .foregroundColor(FlickerColors.textPrimary)
                                Text("We'll mask your review so viewers can choose to reveal it.")
                                    .font(FlickerTypography.caption)
                                    .foregroundColor(FlickerColors.textTertiary)
                            }
                        }
                    }
                    .tint(FlickerColors.brandPrimary)
                    .padding(FlickerSpacing.medium)
                    .background(FlickerColors.surfaceCard.opacity(0.6))
                    .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                    
                    if let error = errorMessage {
                        Text(error)
                            .font(FlickerTypography.caption)
                            .foregroundColor(FlickerColors.error)
                    }
                }
                .padding(FlickerSpacing.medium)
            }
            .background(FlickerColors.backgroundPrimary.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(FlickerColors.textSecondary)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        submit()
                    } label: {
                        if isSubmitting {
                            ProgressView()
                                .tint(FlickerColors.brandPrimary)
                        } else {
                            Text(existingReview == nil ? "Post" : "Save")
                                .font(FlickerTypography.bodyMedium.weight(.bold))
                                .foregroundColor(canSubmit ? FlickerColors.brandPrimary : FlickerColors.textTertiary)
                        }
                    }
                    .disabled(!canSubmit || isSubmitting)
                }
            }
        }
        .presentationDetents([.fraction(0.85), .large])
        .presentationDragIndicator(.visible)
    }
    
    // MARK: - Star Rating
    
    private var interactiveStarsView: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                ForEach(1...5, id: \.self) { star in
                    Button {
                        rating = Double(star)
                    } label: {
                        Image(systemName: star <= Int(rating) ? "star.fill" : "star")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(star <= Int(rating) ? FlickerColors.brandSecondary : FlickerColors.textTertiary)
                            .scaleEffect(star == Int(rating) ? 1.15 : 1.0)
                            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: rating)
                    }
                    .buttonStyle(.plain)
                }
            }
            
            Text(ratingDescription(for: rating))
                .font(FlickerTypography.caption.weight(.bold))
                .foregroundColor(FlickerColors.brandSecondary)
                .textCase(.uppercase)
        }
        .padding(.vertical, FlickerSpacing.small)
    }
    
    private var canSubmit: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private func ratingDescription(for value: Double) -> String {
        switch Int(value.rounded()) {
        case 1: return "Terrible"
        case 2: return "Mediocre"
        case 3: return "Good"
        case 4: return "Great"
        case 5: return "Masterpiece"
        default: return ""
        }
    }
    
    private func submit() {
        guard canSubmit else { return }
        isSubmitting = true
        errorMessage = nil
        
        Task {
            do {
                try await onSave(rating, title.trimmingCharacters(in: .whitespacesAndNewlines), content.trimmingCharacters(in: .whitespacesAndNewlines), containsSpoilers)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                isSubmitting = false
            }
        }
    }
}
