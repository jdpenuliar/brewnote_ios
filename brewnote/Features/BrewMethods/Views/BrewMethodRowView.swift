import SwiftUI

struct BrewMethodRowView: View {
    let brewMethod: BrewMethod

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(brewMethod.name)
                .font(.body.weight(.medium))

            if let desc = brewMethod.description, !desc.isEmpty {
                Text(desc)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
                    .lineLimit(1)
            }
        }
        .padding(.vertical, 2)
    }
}
