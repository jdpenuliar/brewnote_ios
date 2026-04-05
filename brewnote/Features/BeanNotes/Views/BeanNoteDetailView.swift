import SwiftUI
import Combine
import ConvexMobile

struct BeanNoteDetailView: View {
    let beanNoteId: String
    @State private var beanNote: PopulatedBeanNote?
    @State private var isLoading = true
    @State private var showingEditForm = false
    @State private var cancellable: AnyCancellable?

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
            } else if let beanNote {
                List {
                    Section("Details") {
                        LabeledContent("Title", value: beanNote.title)

                        if let rating = beanNote.personalRating {
                            LabeledContent("Rating") {
                                RatingDisplayView(rating: rating)
                            }
                        }

                        if let beans = beanNote.beans, !beans.isEmpty {
                            LabeledContent("Beans", value: beans.map(\.name).joined(separator: ", "))
                        }

                        if let notes = beanNote.tastingNotes, !notes.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Tasting Notes")
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                                Text(notes)
                            }
                        }

                        if let price = beanNote.price {
                            LabeledContent("Price", value: String(format: "%.2f %@", price, beanNote.currency ?? ""))
                        }

                        if let roastDate = beanNote.roastDate {
                            LabeledContent("Roast Date", value: formatDate(roastDate))
                        }

                        LabeledContent("Added", value: formatDate(beanNote.createdAt))
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Edit") { showingEditForm = true }
                    }
                }
                .sheet(isPresented: $showingEditForm) {
                    NavigationStack {
                        BeanNoteFormView(beanNote: beanNote)
                    }
                }
            }
        }
        .navigationTitle("Bean Note")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { subscribe() }
        .onDisappear { cancellable?.cancel() }
    }

    private func subscribe() {
        cancellable = convexClient.subscribe(
            to: "beanNotes:getBeanNoteById",
            with: ["id": beanNoteId],
            yielding: PopulatedBeanNote.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { _ in },
            receiveValue: { result in
                beanNote = result
                isLoading = false
            }
        )
    }

    private func formatDate(_ epochMs: Double) -> String {
        let date = Date(timeIntervalSince1970: epochMs / 1000)
        return date.formatted(date: .abbreviated, time: .omitted)
    }
}
