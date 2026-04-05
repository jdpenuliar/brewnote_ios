import SwiftUI

struct BeanNoteRowView: View {
    let beanNote: PopulatedBeanNote

    var body: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 4) {
                Text(beanNote.title)
                    .font(.body.weight(.medium))

                if let firstBean = beanNote.beans?.first {
                    Text(firstBean.name)
                        .font(.caption)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }

            Spacer()

            if let rating = beanNote.personalRating {
                RatingDisplayView(rating: rating)
            }
        }
        .padding(.vertical, 2)
    }
}
