import SwiftUI

struct BrewRowView: View {
    let brew: PopulatedBrewNote

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    if let beanName = brew.beans?.first?.name {
                        Text(beanName)
                            .font(.body.weight(.medium))
                    } else {
                        Text("Brew")
                            .font(.body.weight(.medium))
                    }

                    if let method = brew.brewMethodDoc {
                        Text("·")
                            .foregroundStyle(AppTheme.tertiaryText)
                        Text(method.name)
                            .font(.caption)
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }

                Text(formatDate(brew.createdAt))
                    .font(.caption)
                    .foregroundStyle(AppTheme.tertiaryText)
            }

            Spacer()

            if let rating = brew.rating {
                RatingDisplayView(rating: rating)
            }
        }
        .padding(.vertical, 2)
    }

    private func formatDate(_ epochMs: Double) -> String {
        let date = Date(timeIntervalSince1970: epochMs / 1000)
        return date.formatted(date: .abbreviated, time: .omitted)
    }
}
