import SwiftUI
import Combine
import ConvexMobile

struct BrewMethodDetailView: View {
    let brewMethodId: String
    @State private var brewMethod: BrewMethod?
    @State private var isLoading = true
    @State private var showingEditForm = false
    @State private var cancellable: AnyCancellable?

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
            } else if let brewMethod {
                List {
                    Section("Details") {
                        LabeledContent("Name", value: brewMethod.name)

                        if let desc = brewMethod.description, !desc.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Description")
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                                Text(desc)
                            }
                        }

                        LabeledContent("Added", value: formatDate(brewMethod.createdAt))
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Edit") { showingEditForm = true }
                    }
                }
                .sheet(isPresented: $showingEditForm) {
                    NavigationStack {
                        BrewMethodFormView(brewMethod: brewMethod)
                    }
                }
            }
        }
        .navigationTitle("Brew Method")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { subscribe() }
        .onDisappear { cancellable?.cancel() }
    }

    private func subscribe() {
        cancellable = convexClient.subscribe(
            to: "brewMethods:getBrewMethodById",
            with: ["id": brewMethodId],
            yielding: BrewMethod.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { _ in },
            receiveValue: { result in
                brewMethod = result
                isLoading = false
            }
        )
    }

    private func formatDate(_ epochMs: Double) -> String {
        let date = Date(timeIntervalSince1970: epochMs / 1000)
        return date.formatted(date: .abbreviated, time: .omitted)
    }
}
