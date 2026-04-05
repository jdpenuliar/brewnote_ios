import SwiftUI
import Combine
import ConvexMobile

struct EquipmentListView: View {
    @State private var equipment: [PopulatedEquipment] = []
    @State private var isLoading = true
    @State private var showingForm = false
    @State private var searchText = ""
    @State private var cancellable: AnyCancellable?

    private var filteredEquipment: [PopulatedEquipment] {
        if searchText.isEmpty { return equipment }
        return equipment.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            ($0.brand?.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    var body: some View {
        Group {
            if isLoading {
                List { SkeletonListView(count: 6) }
            } else if filteredEquipment.isEmpty {
                EmptyStateView(
                    icon: "wrench.and.screwdriver",
                    title: "No Equipment Yet",
                    message: "Add your coffee brewing equipment.",
                    buttonTitle: "Add Equipment",
                    action: { showingForm = true }
                )
            } else {
                List(filteredEquipment) { item in
                    NavigationLink(value: item) {
                        EquipmentRowView(equipment: item)
                    }
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search equipment")
        .navigationTitle("Equipment")
        .navigationDestination(for: PopulatedEquipment.self) { item in
            EquipmentDetailView(equipmentId: item.id)
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { showingForm = true } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingForm) {
            NavigationStack {
                EquipmentFormView()
            }
        }
        .onAppear { subscribe() }
        .onDisappear { cancellable?.cancel() }
    }

    private func subscribe() {
        cancellable = convexClient.subscribe(
            to: "equipments:getRecentEquipments",
            with: ["paginationOpts": ["numItems": 50.0, "cursor": nil] as [String: ConvexEncodable?]],
            yielding: PaginationResult<PopulatedEquipment>.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { _ in },
            receiveValue: { result in
                equipment = result.page
                isLoading = false
            }
        )
    }
}
