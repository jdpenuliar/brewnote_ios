import SwiftUI
import Combine
import ConvexMobile

struct HomeView: View {
    @State private var recentBrews: [PopulatedBrewNote] = []
    @State private var recentBeans: [Bean] = []
    @State private var homeStats: HomeStats?
    @State private var isLoading = true
    @State private var showingProfile = false
    @State private var showingNewBrew = false
    @State private var cancellables = Set<AnyCancellable>()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // MARK: - Brew Now CTA
                    Button { showingNewBrew = true } label: {
                        HStack {
                            Image(systemName: "cup.and.saucer.fill")
                                .font(.title2)
                            Text("Brew Now")
                                .font(.headline)
                            Spacer()
                            Image(systemName: "arrow.right")
                        }
                        .padding()
                        .background(AppTheme.primaryText)
                        .foregroundStyle(AppTheme.background)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
                    }

                    // MARK: - Stats
                    if let stats = homeStats {
                        HStack(spacing: 12) {
                            StatCardView(title: "Brews This Week", value: "\(stats.brewsThisWeek)")
                            if let topMethod = stats.topBrewMethod {
                                StatCardView(title: "Top Method", value: topMethod)
                            }
                        }
                    }

                    // MARK: - Recent Brews
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent Brews")
                            .font(.headline)

                        if recentBrews.isEmpty && !isLoading {
                            Text("No brews yet")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                        } else {
                            ForEach(recentBrews.prefix(5)) { brew in
                                NavigationLink(value: brew) {
                                    BrewRowView(brew: brew)
                                }
                                .tint(AppTheme.primaryText)
                            }
                        }
                    }

                    // MARK: - Active Beans
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Active Beans")
                            .font(.headline)

                        if recentBeans.isEmpty && !isLoading {
                            Text("No beans yet")
                                .font(.subheadline)
                                .foregroundStyle(AppTheme.secondaryText)
                        } else {
                            ForEach(recentBeans.prefix(5)) { bean in
                                NavigationLink(value: bean) {
                                    BeanRowView(bean: bean)
                                }
                                .tint(AppTheme.primaryText)
                            }
                        }
                    }

                    // MARK: - Library
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Library")
                            .font(.headline)

                        LazyVGrid(columns: [
                            GridItem(.flexible()),
                            GridItem(.flexible())
                        ], spacing: 12) {
                            NavigationLink(destination: EquipmentListView()) {
                                LibraryCardView(icon: "wrench.and.screwdriver", title: "Equipment")
                            }
                            NavigationLink(destination: BrewMethodsListView()) {
                                LibraryCardView(icon: "list.bullet", title: "Brew Methods")
                            }
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("BrewNote")
            .navigationDestination(for: PopulatedBrewNote.self) { brew in
                BrewDetailView(brewNoteId: brew.id)
            }
            .navigationDestination(for: Bean.self) { bean in
                BeanDetailView(beanId: bean.id)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingProfile = true } label: {
                        Image(systemName: "person.circle")
                    }
                }
            }
            .sheet(isPresented: $showingProfile) {
                NavigationStack {
                    ProfileView()
                }
            }
            .sheet(isPresented: $showingNewBrew) {
                NavigationStack {
                    BrewFormView()
                }
            }
            .onAppear { loadData() }
        }
    }

    private func loadData() {
        // Logger placeholder: add subscription lifecycle logging here, e.g. Datadog.

        // Recent brews
        convexClient.subscribe(
            to: "brewNotes:getRecentBrewNotes",
            with: ["paginationOpts": ["numItems": 5.0, "cursor": nil] as [String: ConvexEncodable?]],
            yielding: PaginationResult<PopulatedBrewNote>.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { completion in
                switch completion {
                case .finished:
                    // Logger placeholder: add success logging here, e.g. Datadog.
                    print("Finished")
                case .failure(let error):
                    // Logger placeholder: add error logging here, e.g. Datadog.
                    print("Error")
                    _ = error
                }
            },
            receiveValue: { result in
                // Logger placeholder: add payload logging here, e.g. Datadog.
                recentBrews = result.page
                isLoading = false
            }
        )
        .store(in: &cancellables)

        // Recent beans
        convexClient.subscribe(
            to: "beans:getRecentBeans",
            with: ["paginationOpts": ["numItems": 5.0, "cursor": nil] as [String: ConvexEncodable?]],
            yielding: PaginationResult<Bean>.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { completion in
                switch completion {
                case .finished:
                    print("finished")
                    // Logger placeholder: add success logging here, e.g. Datadog.
                case .failure(let error):
                    print("error")
                    // Logger placeholder: add error logging here, e.g. Datadog.
                    _ = error
                }
            },
            receiveValue: { result in
                // Logger placeholder: add payload logging here, e.g. Datadog.
                recentBeans = result.page
            }
        )
        .store(in: &cancellables)

        // Home stats
        convexClient.subscribe(
            to: "home:getHomeStats",
            yielding: HomeStats.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { completion in
                switch completion {
                case .finished:
                    // Logger placeholder: add success logging here, e.g. Datadog.
                case .failure(let error):
                    // Logger placeholder: add error logging here, e.g. Datadog.
                    _ = error
                }
            },
            receiveValue: { stats in
                // Logger placeholder: add payload logging here, e.g. Datadog.
                homeStats = stats
            }
        )
        .store(in: &cancellables)
    }
}

// MARK: - Supporting Views

struct StatCardView: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(AppTheme.secondaryText)
            Text(value)
                .font(.title3.weight(.semibold))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
    }
}

struct LibraryCardView: View {
    let icon: String
    let title: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
            Text(title)
                .font(.subheadline.weight(.medium))
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(AppTheme.cardBackground)
        .foregroundStyle(AppTheme.primaryText)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cardCornerRadius))
    }
}
