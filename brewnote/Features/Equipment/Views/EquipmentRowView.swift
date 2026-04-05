import SwiftUI

struct EquipmentRowView: View {
    let equipment: PopulatedEquipment

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(equipment.name)
                .font(.body.weight(.medium))

            if let brand = equipment.brand, !brand.isEmpty {
                Text(brand)
                    .font(.caption)
                    .foregroundStyle(AppTheme.secondaryText)
            }
        }
        .padding(.vertical, 2)
    }
}
