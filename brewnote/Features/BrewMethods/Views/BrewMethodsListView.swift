import SwiftUI
import Combine
import ConvexMobile

struct BrewMethodsListView: View {
    @State private var brewMethods: [BrewMethod] = []
    @State private var isLoading = true
    @State private var showingForm = false
    @State private var searchText = ""
    @State private var cancellable: AnyCancellable?

    private var filteredMethods: [BrewMethod] {
        if searchText.isEmpty { return brewMethods }
        return brewMethods.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        Group {
            if isLoading {
                List { SkeletonListView(count: 6) }
            } else if filteredMethods.isEmpty {
                EmptyStateView(
                    icon: "list.bullet",
                    title: "No Brew Methods Yet",
                    message: "Add your preferred brewing methods.",
                    buttonTitle: "Add Brew Method",
                    action: { showingForm = true }
                )
            } else {
                List(filteredMethods) { method in
                    NavigationLink(value: method) {
                        BrewMethodRowView(brewMethod: method)
                    }
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search brew methods")
        .navigationTitle("Brew Methods")
        .navigationDestination(for: BrewMethod.self) { method in
            BrewMethodDetailView(brewMethodId: method.id)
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
                BrewMethodFormView()
            }
        }
        .onAppear { subscribe() }
        .onDisappear { cancellable?.cancel() }
    }

    private func subscribe() {
        cancellable = convexClient.subscribe(
            to: "brewMethods:getRecentBrewMethods",
            with: ["paginationOpts": ["numItems": 50.0, "cursor": nil] as [String: ConvexEncodable?]],
            yielding: PaginationResult<BrewMethod>.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { _ in },
            receiveValue: { result in
                brewMethods = result.page
                isLoading = false
            }
        )
    }
}
