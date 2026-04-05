import SwiftUI
import ConvexMobile

struct BrewMethodFormView: View {
    @Environment(\.dismiss) private var dismiss

    let editingBrewMethod: BrewMethod?

    @State private var name = ""
    @State private var descriptionText = ""
    @State private var isSaving = false

    var isEditing: Bool { editingBrewMethod != nil }
    var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    init(brewMethod: BrewMethod? = nil) {
        self.editingBrewMethod = brewMethod
    }

    var body: some View {
        Form {
            Section("Info") {
                TextField("Name", text: $name)
            }

            Section("Description") {
                TextEditor(text: $descriptionText)
                    .frame(minHeight: 80)
            }
        }
        .navigationTitle(isEditing ? "Edit Brew Method" : "Add Brew Method")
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
        .onAppear { prefillIfEditing() }
    }

    private func prefillIfEditing() {
        guard let method = editingBrewMethod else { return }
        name = method.name
        descriptionText = method.description ?? ""
    }

    private func save() {
        guard canSave else { return }
        isSaving = true

        Task {
            do {
                // Logger placeholder: add mutation start logging here, e.g. Datadog.
                var args: [String: ConvexEncodable?] = [
                    "name": name.trimmingCharacters(in: .whitespaces),
                ]
                if !descriptionText.isEmpty { args["description"] = descriptionText }
                if let existing = editingBrewMethod { args["id"] = existing.id }

                // Logger placeholder: add mutation payload logging here, e.g. Datadog.
                try await convexClient.mutation("brewMethods:upsertBrewMethod", with: args)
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
