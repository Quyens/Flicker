import SwiftUI

/// Bottom sheet allowing users to modify profile display name and avatar (ROADMAP Phase 10).
public struct EditProfileSheet: View {
    let user: User
    let onSave: (String, URL?) -> Void
    let onDismiss: () -> Void
    
    @State private var name: String
    @State private var avatarURLString: String
    
    public init(
        user: User,
        onSave: @escaping (String, URL?) -> Void,
        onDismiss: @escaping () -> Void
    ) {
        self.user = user
        self._name = State(initialValue: user.name)
        self._avatarURLString = State(initialValue: user.avatarURL?.absoluteString ?? "")
        self.onSave = onSave
        self.onDismiss = onDismiss
    }
    
    public var body: some View {
        NavigationStack {
            ZStack {
                FlickerColors.backgroundPrimary.ignoresSafeArea()
                
                VStack(spacing: FlickerSpacing.large) {
                    VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                        Text("Display Name")
                            .font(FlickerTypography.titleSmall)
                            .foregroundStyle(FlickerColors.textPrimary)
                        
                        TextField("Your Name", text: $name)
                            .font(FlickerTypography.bodyMedium)
                            .foregroundStyle(FlickerColors.textPrimary)
                            .padding(FlickerSpacing.medium)
                            .background(FlickerColors.surfaceCard)
                            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                            .overlay(
                                RoundedRectangle(cornerRadius: FlickerRadius.medium)
                                    .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                            )
                    }
                    
                    VStack(alignment: .leading, spacing: FlickerSpacing.small) {
                        Text("Avatar Image URL (Optional)")
                            .font(FlickerTypography.titleSmall)
                            .foregroundStyle(FlickerColors.textPrimary)
                        
                        TextField("https://...", text: $avatarURLString)
                            .font(FlickerTypography.bodyMedium)
                            .foregroundStyle(FlickerColors.textPrimary)
                            .keyboardType(.URL)
                            .textInputAutocapitalization(.never)
                            .padding(FlickerSpacing.medium)
                            .background(FlickerColors.surfaceCard)
                            .clipShape(RoundedRectangle(cornerRadius: FlickerRadius.medium))
                            .overlay(
                                RoundedRectangle(cornerRadius: FlickerRadius.medium)
                                    .stroke(FlickerColors.borderSubtle, lineWidth: 1)
                            )
                    }
                    
                    Spacer()
                    
                    FlickerButton(
                        title: "Save Changes",
                        icon: "checkmark",
                        style: .primary,
                        size: .large
                    ) {
                        let parsedURL = URL(string: avatarURLString.trimmingCharacters(in: .whitespacesAndNewlines))
                        onSave(name.trimmingCharacters(in: .whitespacesAndNewlines), parsedURL)
                        onDismiss()
                    }
                }
                .padding(FlickerSpacing.large)
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel", action: onDismiss)
                        .foregroundStyle(FlickerColors.textSecondary)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
