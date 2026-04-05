import SwiftUI
import ConvexMobile

struct EquipmentFormView: View {
    @Environment(\.dismiss) private var dismiss

    let editingEquipment: PopulatedEquipment?

    @State private var name = ""
    @State private var brand = ""
    @State private var isSaving = false

    var isEditing: Bool { editingEquipment != nil }
    var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    init(equipment: PopulatedEquipment? = nil) {
        self.editingEquipment = equipment
    }

    var body: some View {
        Form {
            Section("Info") {
                TextField("Name", text: $name)
                TextField("Brand (optional)", text: $brand)
            }
        }
        .navigationTitle(isEditing ? "Edit Equipment" : "Add Equipment")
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
        guard let eq = editingEquipment else { return }
        name = eq.name
        brand = eq.brand ?? ""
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
                if !brand.isEmpty { args["brand"] = brand.trimmingCharacters(in: .whitespaces) }
                if let existing = editingEquipment { args["id"] = existing.id }

                // Logger placeholder: add mutation payload logging here, e.g. Datadog.
                try await convexClient.mutation("equipments:upsertEquipments", with: args)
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
