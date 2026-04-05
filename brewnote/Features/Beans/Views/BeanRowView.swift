import SwiftUI

struct BeanRowView: View {
    let bean: Bean

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(bean.name)
                .font(.body.weight(.medium))

            HStack(spacing: 8) {
                Text(bean.countryOfOrigin)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)

                if !bean.species.isEmpty {
                    Text(bean.species.map(\.displayName).joined(separator: ", "))
                        .font(.caption)
                        .foregroundStyle(AppTheme.tertiaryText)
                }
            }
        }
        .padding(.vertical, 2)
    }
}
