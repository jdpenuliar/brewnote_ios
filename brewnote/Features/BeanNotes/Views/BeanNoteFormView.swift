import SwiftUI
import Combine
import ConvexMobile

struct BeanNoteFormView: View {
    @Environment(\.dismiss) private var dismiss

    let editingBeanNote: PopulatedBeanNote?

    @State private var title = ""
    @State private var personalRating: Int = 0
    @State private var tastingNotes = ""
    @State private var selectedBeanIds: [String] = []
    @State private var isSaving = false
    @State private var showingBeanPicker = false

    // Picker data
    @State private var availableBeans: [Bean] = []
    @State private var cancellable: AnyCancellable?

    var isEditing: Bool { editingBeanNote != nil }
    var canSave: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty }

    init(beanNote: PopulatedBeanNote? = nil) {
        self.editingBeanNote = beanNote
    }

    var body: some View {
        Form {
            Section("Info") {
                TextField("Title", text: $title)
            }

            Section("Beans") {
                Button { showingBeanPicker = true } label: {
                    HStack {
                        Text("Select Beans")
                        Spacer()
                        Text("\(selectedBeanIds.count) selected")
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
                .tint(AppTheme.primaryText)
            }

            Section("Rating") {
                RatingView(rating: $personalRating)
            }

            Section("Tasting Notes") {
                TextEditor(text: $tastingNotes)
                    .frame(minHeight: 100)
            }
        }
        .navigationTitle(isEditing ? "Edit Bean Note" : "Add Bean Note")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(isEditing ? "Save" : "Add") { save() }
                    .disabled(!canSave || isSaving)
            }
        }
        .sheet(isPresented: $showingBeanPicker) {
            SearchablePicker(
                title: "Beans",
                items: availableBeans,
                selectedIds: $selectedBeanIds,
                idKeyPath: \.id,
                displayName: \.name,
                subtitle: { $0.countryOfOrigin }
            )
        }
        .onAppear {
            loadPickerData()
            prefillIfEditing()
        }
        .onDisappear { cancellable?.cancel() }
    }

    private func prefillIfEditing() {
        guard let note = editingBeanNote else { return }
        title = note.title
        personalRating = note.personalRating ?? 0
        tastingNotes = note.tastingNotes ?? ""
        selectedBeanIds = note.beans?.map(\.id) ?? []
    }

    private func loadPickerData() {
        cancellable = convexClient.subscribe(
            to: "beans:getRecentBeans",
            with: ["paginationOpts": ["numItems": 100.0, "cursor": nil] as [String: ConvexEncodable?]],
            yielding: PaginationResult<Bean>.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { _ in },
            receiveValue: { result in availableBeans = result.page }
        )
    }

    private func save() {
        guard canSave else { return }
        isSaving = true

        Task {
            do {
                // Logger placeholder: add mutation start logging here, e.g. Datadog.
                var args: [String: ConvexEncodable?] = [
                    "title": title.trimmingCharacters(in: .whitespaces),
                ]
                if personalRating > 0 { args["personalRating"] = Double(personalRating) }
                if !tastingNotes.isEmpty { args["tastingNotes"] = tastingNotes }
                if !selectedBeanIds.isEmpty { args["beanIds"] = selectedBeanIds as [ConvexEncodable?] }
                if let existing = editingBeanNote { args["id"] = existing.id }

                // Logger placeholder: add mutation payload logging here, e.g. Datadog.
                try await convexClient.mutation("beanNotes:upsertBeanNote", with: args)
                // Logger placeholder: add mutation success logging here, e.g. Datadog.
                isSaving = false
                dismiss()
            } catch {
                // Logger placeholder: add mutation error logging here, e.g. Datadog.
                _ = error
                isSaving = false
            }
        }
    }
}
