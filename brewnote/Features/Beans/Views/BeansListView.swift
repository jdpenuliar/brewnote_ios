import SwiftUI
import Combine
import ConvexMobile

struct BeansListView: View {
    @State private var beans: [Bean] = []
    @State private var isLoading = true
    @State private var showingForm = false
    @State private var searchText = ""
    @State private var cancellable: AnyCancellable?

    private var filteredBeans: [Bean] {
        if searchText.isEmpty { return beans }
        return beans.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.countryOfOrigin.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading {
                    List { SkeletonListView(count: 6) }
                } else if filteredBeans.isEmpty {
                    EmptyStateView(
                        icon: "leaf",
                        title: "No Beans Yet",
                        message: "Add your first coffee bean to get started.",
                        buttonTitle: "Add Bean",
                        action: { showingForm = true }
                    )
                } else {
                    List(filteredBeans) { bean in
                        NavigationLink(value: bean) {
                            BeanRowView(bean: bean)
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search beans")
            .navigationTitle("Beans")
            .navigationDestination(for: Bean.self) { bean in
                BeanDetailView(beanId: bean.id)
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
                    BeanFormView()
                }
            }
            .onAppear { subscribe() }
            .onDisappear { cancellable?.cancel() }
        }
    }

    private func subscribe() {
        cancellable = convexClient.subscribe(
            to: "beans:getRecentBeans",
            with: ["paginationOpts": ["numItems": 50.0, "cursor": nil] as [String: ConvexEncodable?]],
            yielding: PaginationResult<Bean>.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { _ in },
            receiveValue: { result in
                beans = result.page
                isLoading = false
            }
        )
    }
}
