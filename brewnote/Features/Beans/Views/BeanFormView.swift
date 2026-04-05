import SwiftUI
import ConvexMobile

struct BeanFormView: View {
    @Environment(\.dismiss) private var dismiss

    let editingBean: Bean?

    @State private var name = ""
    @State private var countryOfOrigin = ""
    @State private var species: [Species] = []
    @State private var isSaving = false

    var isEditing: Bool { editingBean != nil }
    var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        !countryOfOrigin.trimmingCharacters(in: .whitespaces).isEmpty
    }

    init(bean: Bean? = nil) {
        self.editingBean = bean
    }

    var body: some View {
        Form {
            Section("Bean Info") {
                TextField("Name", text: $name)
                TextField("Country of Origin", text: $countryOfOrigin)
            }

            Section("Species") {
                MultiPillSelector(
                    title: "Species",
                    selections: $species,
                    displayName: \.displayName
                )
            }
        }
        .navigationTitle(isEditing ? "Edit Bean" : "Add Bean")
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
        guard let bean = editingBean else { return }
        name = bean.name
        countryOfOrigin = bean.countryOfOrigin
        species = bean.species
    }

    private func save() {
        guard canSave else { return }
        isSaving = true

        Task {
            do {
                // Logger placeholder: add mutation start logging here, e.g. Datadog.
                var args: [String: ConvexEncodable?] = [
                    "name": name.trimmingCharacters(in: .whitespaces),
                    "countryOfOrigin": countryOfOrigin.trimmingCharacters(in: .whitespaces),
                    "species": species.map { $0.rawValue } as [ConvexEncodable?],
                ]
                if let bean = editingBean { args["id"] = bean.id }

                // Logger placeholder: add mutation payload logging here, e.g. Datadog.
                try await convexClient.mutation("beans:upsertBeans", with: args)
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
