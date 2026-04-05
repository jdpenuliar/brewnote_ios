import SwiftUI
import Combine
import ConvexMobile

struct EquipmentDetailView: View {
    let equipmentId: String
    @State private var equipment: PopulatedEquipment?
    @State private var isLoading = true
    @State private var showingEditForm = false
    @State private var cancellable: AnyCancellable?

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
            } else if let equipment {
                List {
                    Section("Details") {
                        LabeledContent("Name", value: equipment.name)

                        if let brand = equipment.brand, !brand.isEmpty {
                            LabeledContent("Brand", value: brand)
                        }

                        LabeledContent("Added", value: formatDate(equipment.createdAt))
                    }

                    if let vendors = equipment.vendors, !vendors.isEmpty {
                        Section("Where to Buy") {
                            ForEach(vendors) { vendor in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(vendor.name)
                                        .font(.body)
                                    if let url = vendor.url, !url.isEmpty,
                                       let link = URL(string: url) {
                                        Link(url, destination: link)
                                            .font(.caption)
                                    }
                                }
                            }
                        }
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Edit") { showingEditForm = true }
                    }
                }
                .sheet(isPresented: $showingEditForm) {
                    NavigationStack {
                        EquipmentFormView(equipment: equipment)
                    }
                }
            }
        }
        .navigationTitle("Equipment")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { subscribe() }
        .onDisappear { cancellable?.cancel() }
    }

    private func subscribe() {
        cancellable = convexClient.subscribe(
            to: "equipments:getEquipmentById",
            with: ["id": equipmentId],
            yielding: PopulatedEquipment.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { _ in },
            receiveValue: { result in
                equipment = result
                isLoading = false
            }
        )
    }

    private func formatDate(_ epochMs: Double) -> String {
        let date = Date(timeIntervalSince1970: epochMs / 1000)
        return date.formatted(date: .abbreviated, time: .omitted)
    }
}
