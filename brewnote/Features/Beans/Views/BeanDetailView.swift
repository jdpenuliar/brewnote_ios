import SwiftUI
import Combine
import ConvexMobile

struct BeanDetailView: View {
    let beanId: String
    @State private var bean: Bean?
    @State private var isLoading = true
    @State private var showingEditForm = false
    @State private var cancellable: AnyCancellable?

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
            } else if let bean {
                List {
                    Section("Details") {
                        LabeledContent("Name", value: bean.name)
                        LabeledContent("Country of Origin", value: bean.countryOfOrigin)

                        if !bean.species.isEmpty {
                            LabeledContent("Species") {
                                HStack(spacing: 4) {
                                    ForEach(bean.species) { species in
                                        Text(species.displayName)
                                            .font(.caption)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(AppTheme.secondaryFill)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }

                        LabeledContent("Added", value: formatDate(bean.createdAt))
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Edit") { showingEditForm = true }
                    }
                }
                .sheet(isPresented: $showingEditForm) {
                    NavigationStack {
                        BeanFormView(bean: bean)
                    }
                }
            }
        }
        .navigationTitle(bean?.name ?? "Bean")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { subscribe() }
        .onDisappear { cancellable?.cancel() }
    }

    private func subscribe() {
        cancellable = convexClient.subscribe(
            to: "beans:getBeanById",
            with: ["id": beanId],
            yielding: Bean.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { _ in },
            receiveValue: { result in
                bean = result
                isLoading = false
            }
        )
    }

    private func formatDate(_ epochMs: Double) -> String {
        let date = Date(timeIntervalSince1970: epochMs / 1000)
        return date.formatted(date: .abbreviated, time: .omitted)
    }
}
