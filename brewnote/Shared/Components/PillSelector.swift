import SwiftUI

/// Single-select pill row for enums (e.g., Roast)
struct PillSelector<T: Hashable & Identifiable & CaseIterable>: View where T.AllCases: RandomAccessCollection {
    let title: String
    @Binding var selection: T?
    let displayName: (T) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(T.allCases)) { item in
                        Text(displayName(item))
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                selection == item
                                    ? AppTheme.primaryText
                                    : AppTheme.secondaryFill
                            )
                            .foregroundStyle(
                                selection == item
                                    ? AppTheme.background
                                    : AppTheme.primaryText
                            )
                            .clipShape(Capsule())
                            .onTapGesture {
                                selection = (selection == item) ? nil : item
                            }
                    }
                }
            }
        }
    }
}

/// Multi-select pill row for arrays (e.g., Species on Bean)
struct MultiPillSelector<T: Hashable & Identifiable & CaseIterable>: View where T.AllCases: RandomAccessCollection {
    let title: String
    @Binding var selections: [T]
    let displayName: (T) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(AppTheme.secondaryText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(T.allCases)) { item in
                        let isSelected = selections.contains(item)
                        Text(displayName(item))
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(isSelected ? AppTheme.primaryText : AppTheme.secondaryFill)
                            .foregroundStyle(isSelected ? AppTheme.background : AppTheme.primaryText)
                            .clipShape(Capsule())
                            .onTapGesture {
                                if isSelected {
                                    selections.removeAll { $0 == item }
                                } else {
                                    selections.append(item)
                                }
                            }
                    }
                }
            }
        }
    }
}
