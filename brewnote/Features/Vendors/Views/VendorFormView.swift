import SwiftUI
import ConvexMobile

struct VendorFormView: View {
    @Environment(\.dismiss) private var dismiss

    let editingVendor: PopulatedVendor?

    @State private var name = ""
    @State private var vendorType: VendorType = .online
    @State private var url = ""
    @State private var isSaving = false

    var isEditing: Bool { editingVendor != nil }
    var canSave: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    init(vendor: PopulatedVendor? = nil) {
        self.editingVendor = vendor
    }

    var body: some View {
        Form {
            Section("Info") {
                TextField("Name", text: $name)
            }

            Section("Type") {
                Picker("Type", selection: $vendorType) {
                    ForEach(VendorType.allCases) { type in
                        Text(type.displayName).tag(type)
                    }
                }
                .pickerStyle(.segmented)
            }

            Section("URL") {
                TextField("https://example.com", text: $url)
                    .textContentType(.URL)
                    .autocapitalization(.none)
            }
        }
        .navigationTitle(isEditing ? "Edit Vendor" : "Add Vendor")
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
        guard let vendor = editingVendor else { return }
        name = vendor.name
        if let type = vendor.type, let vt = VendorType(rawValue: type) {
            vendorType = vt
        }
        url = vendor.url ?? ""
    }

    private func save() {
        guard canSave else { return }
        isSaving = true

        Task {
            do {
                // Logger placeholder: add mutation start logging here, e.g. Datadog.
                var args: [String: ConvexEncodable?] = [
                    "name": name.trimmingCharacters(in: .whitespaces),
                    "type": vendorType.rawValue,
                ]
                if !url.isEmpty { args["url"] = url }
                if let existing = editingVendor { args["id"] = existing.id }

                // Logger placeholder: add mutation payload logging here, e.g. Datadog.
                try await convexClient.mutation("vendors:upsertVendor", with: args)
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
