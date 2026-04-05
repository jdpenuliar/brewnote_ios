import SwiftUI
import Combine
import ConvexMobile

struct BrewsListView: View {
    @State private var brews: [PopulatedBrewNote] = []
    @State private var isLoading = true
    @State private var showingForm = false
    @State private var searchText = ""
    @State private var cancellable: AnyCancellable?

    private var filteredBrews: [PopulatedBrewNote] {
        if searchText.isEmpty { return brews }
        return brews.filter {
            $0.beans?.first?.name.localizedCaseInsensitiveContains(searchText) ?? false ||
            ($0.brewMethodDoc?.name.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    List { SkeletonListView(count: 6) }
                } else if filteredBrews.isEmpty {
                    EmptyStateView(
                        icon: "cup.and.saucer",
                        title: "No Brews Yet",
                        message: "Record your first coffee brew.",
                        buttonTitle: "New Brew",
                        action: { showingForm = true }
                    )
                } else {
                    List(filteredBrews) { brew in
                        NavigationLink(value: brew) {
                            BrewRowView(brew: brew)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search brews")
            .navigationTitle("Brews")
            .navigationDestination(for: PopulatedBrewNote.self) { brew in
                BrewDetailView(brewNoteId: brew.id)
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
                    BrewFormView()
                }
            }
            .onAppear { subscribe() }
            .onDisappear { cancellable?.cancel() }
        }
    }

    private func subscribe() {
        cancellable = convexClient.subscribe(
            to: "brewNotes:getRecentBrewNotes",
            with: ["paginationOpts": ["numItems": 50.0, "cursor": nil] as [String: ConvexEncodable?]],
            yielding: PaginationResult<PopulatedBrewNote>.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { _ in },
            receiveValue: { result in
                brews = result.page
                isLoading = false
            }
        )
    }
}
