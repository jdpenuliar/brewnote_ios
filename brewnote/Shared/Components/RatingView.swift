import SwiftUI

/// Interactive rating view using filled/empty circles (1-5)
struct RatingView: View {
    @Binding var rating: Int
    let maxRating: Int = 5

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...maxRating, id: \.self) { value in
                Image(systemName: value <= rating ? "circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(value <= rating ? AppTheme.primaryText : AppTheme.secondaryFill)
                    .onTapGesture {
                        rating = (rating == value) ? 0 : value
                    }
            }
        }
    }
}

/// Read-only rating display for detail views
struct RatingDisplayView: View {
    let rating: Int
    let maxRating: Int = 5

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...maxRating, id: \.self) { value in
                Image(systemName: value <= rating ? "circle.fill" : "circle")
                    .font(.caption)
                    .foregroundStyle(value <= rating ? AppTheme.primaryText : AppTheme.secondaryFill)
            }
        }
    }
}
