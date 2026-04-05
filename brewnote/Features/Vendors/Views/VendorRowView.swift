import SwiftUI

struct VendorRowView: View {
    let vendor: PopulatedVendor

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(vendor.name)
                    .font(.body.weight(.medium))
            }

            Spacer()

            if let type = vendor.type {
                Text(type.capitalized)
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(AppTheme.secondaryFill)
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 2)
    }
}
