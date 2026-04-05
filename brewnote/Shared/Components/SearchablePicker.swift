import SwiftUI

/// Sheet-based multi-select list with search for picking related items
struct SearchablePicker<T: Identifiable & Equatable>: View {
    let title: String
    let items: [T]
    @Binding var selectedIds: [String]
    let idKeyPath: KeyPath<T, String>
    let displayName: (T) -> String
    let subtitle: ((T) -> String)?

    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""

    init(
        title: String,
        items: [T],
        selectedIds: Binding<[String]>,
        idKeyPath: KeyPath<T, String>,
        displayName: @escaping (T) -> String,
        subtitle: ((T) -> String)? = nil
    ) {
        self.title = title
        self.items = items
        self._selectedIds = selectedIds
        self.idKeyPath = idKeyPath
        self.displayName = displayName
        self.subtitle = subtitle
    }

    private var filteredItems: [T] {
        if searchText.isEmpty { return items }
        return items.filter { displayName($0).localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            List(filteredItems) { item in
                let itemId = item[keyPath: idKeyPath]
                let isSelected = selectedIds.contains(itemId)
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(displayName(item))
                            .font(.body)
                        if let subtitle, !subtitle(item).isEmpty {
                            Text(subtitle(item))
                                .font(.caption)
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                    }
                    Spacer()
                    if isSelected {
                        Image(systemName: "checkmark")
                            .foregroundStyle(AppTheme.primaryText)
                            .fontWeight(.semibold)
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if isSelected {
                        selectedIds.removeAll { $0 == itemId }
                    } else {
                        selectedIds.append(itemId)
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search \(title.lowercased())")
            .navigationTitle("Select \(title)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
