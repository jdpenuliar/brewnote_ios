import SwiftUI
import Combine
import ConvexMobile

struct VendorsListView: View {
    @State private var vendors: [PopulatedVendor] = []
    @State private var isLoading = true
    @State private var showingForm = false
    @State private var searchText = ""
    @State private var cancellable: AnyCancellable?

    private var filteredVendors: [PopulatedVendor] {
        if searchText.isEmpty { return vendors }
        return vendors.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    List { SkeletonListView(count: 6) }
                } else if filteredVendors.isEmpty {
                    EmptyStateView(
                        icon: "storefront",
                        title: "No Vendors Yet",
                        message: "Add vendors where you buy your coffee beans and equipment.",
                        buttonTitle: "Add Vendor",
                        action: { showingForm = true }
                    )
                } else {
                    List(filteredVendors) { vendor in
                        NavigationLink(value: vendor) {
                            VendorRowView(vendor: vendor)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search vendors")
            .navigationTitle("Vendors")
            .navigationDestination(for: PopulatedVendor.self) { vendor in
                VendorDetailView(vendorId: vendor.id)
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
                    VendorFormView()
                }
            }
            .onAppear { subscribe() }
            .onDisappear { cancellable?.cancel() }
        }
    }

    private func subscribe() {
        cancellable = convexClient.subscribe(
            to: "vendors:getRecentVendors",
            with: ["paginationOpts": ["numItems": 50.0, "cursor": nil] as [String: ConvexEncodable?]],
            yielding: PaginationResult<PopulatedVendor>.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { _ in },
            receiveValue: { result in
                vendors = result.page
                isLoading = false
            }
        )
    }
}
