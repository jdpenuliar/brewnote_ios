import SwiftUI
import ClerkKit

struct ProfileView: View {
    @Environment(Clerk.self) private var clerk
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        List {
            if let user = clerk.user {
                Section {
                    HStack(spacing: 12) {
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 44))
                            .foregroundStyle(AppTheme.secondaryText)
                        VStack(alignment: .leading, spacing: 2) {
                            Text([user.firstName, user.lastName].compactMap { $0 }.joined(separator: " ").isEmpty
                                ? "User"
                                : [user.firstName, user.lastName].compactMap { $0 }.joined(separator: " "))
                                .font(.headline)
                            if let email = user.primaryEmailAddress?.emailAddress {
                                Text(email)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
            }

            Section {
                Button(role: .destructive) {
                    Task {
                        try? await clerk.auth.signOut()
                    }
                } label: {
                    Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                }
            }
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done") { dismiss() }
            }
        }
    }
}
