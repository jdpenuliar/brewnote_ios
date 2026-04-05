import SwiftUI
import Combine
import ConvexMobile

struct BeanNotesListView: View {
    @State private var beanNotes: [PopulatedBeanNote] = []
    @State private var isLoading = true
    @State private var showingForm = false
    @State private var searchText = ""
    @State private var cancellable: AnyCancellable?

    private var filteredNotes: [PopulatedBeanNote] {
        if searchText.isEmpty { return beanNotes }
        return beanNotes.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            ($0.beans?.first?.name.localizedCaseInsensitiveContains(searchText) ?? false)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    List { SkeletonListView(count: 6) }
                } else if filteredNotes.isEmpty {
                    EmptyStateView(
                        icon: "note.text",
                        title: "No Bean Notes Yet",
                        message: "Record tasting notes for your coffee beans.",
                        buttonTitle: "Add Bean Note",
                        action: { showingForm = true }
                    )
                } else {
                    List(filteredNotes) { note in
                        NavigationLink(value: note) {
                            BeanNoteRowView(beanNote: note)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search bean notes")
            .navigationTitle("Bean Notes")
            .navigationDestination(for: PopulatedBeanNote.self) { note in
                BeanNoteDetailView(beanNoteId: note.id)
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
                    BeanNoteFormView()
                }
            }
            .onAppear { subscribe() }
            .onDisappear { cancellable?.cancel() }
        }
    }

    private func subscribe() {
        cancellable = convexClient.subscribe(
            to: "beanNotes:getRecentBeanNotes",
            with: ["paginationOpts": ["numItems": 50.0, "cursor": nil] as [String: ConvexEncodable?]],
            yielding: PaginationResult<PopulatedBeanNote>.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { _ in },
            receiveValue: { result in
                beanNotes = result.page
                isLoading = false
            }
        )
    }
}
