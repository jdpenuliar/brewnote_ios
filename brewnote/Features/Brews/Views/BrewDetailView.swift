import SwiftUI
import Combine
import ConvexMobile

struct BrewDetailView: View {
    let brewNoteId: String
    @State private var brew: PopulatedBrewNote?
    @State private var isLoading = true
    @State private var showingEditForm = false
    @State private var cancellable: AnyCancellable?

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
            } else if let brew {
                List {
                    Section("Brew Info") {
                        LabeledContent("Date", value: formatDate(brew.createdAt))

                        if let rating = brew.rating {
                            LabeledContent("Rating") {
                                RatingDisplayView(rating: rating)
                            }
                        }

                        if let method = brew.brewMethodDoc {
                            LabeledContent("Brew Method", value: method.name)
                        }

                        if let beans = brew.beans, !beans.isEmpty {
                            LabeledContent("Beans", value: beans.map(\.name).joined(separator: ", "))
                        }
                    }

                    Section("Parameters") {
                        if let grindSize = brew.grindSize {
                            LabeledContent("Grind Size", value: "\(grindSize)/20")
                        }

                        if let roast = brew.roast {
                            LabeledContent("Roast", value: roast.replacingOccurrences(of: "_", with: " ").capitalized)
                        }

                        if let weight = brew.beansWeight {
                            let unit = brew.beansWeightType ?? "GRAMS"
                            let unitLabel = unit == "GRAMS" ? "g" : "oz"
                            LabeledContent("Dose", value: "\(String(format: "%.1f", weight)) \(unitLabel)")
                        }

                        if let temp = brew.brewTemperature {
                            let unit = brew.brewTemperatureType ?? "CELSIUS"
                            let unitLabel = unit == "CELSIUS" ? "°C" : "°F"
                            LabeledContent("Temperature", value: "\(String(format: "%.0f", temp))\(unitLabel)")
                        }

                        if let brewTime = brew.brewTime {
                            let mins = brewTime / 60
                            let secs = brewTime % 60
                            LabeledContent("Brew Time", value: mins > 0 ? "\(mins)m \(secs)s" : "\(secs)s")
                        }

                        if let ratio = brew.waterToGrindRatio, !ratio.isEmpty {
                            LabeledContent("Water:Grind Ratio", value: ratio)
                        }
                    }

                    if let equipment = brew.equipment, !equipment.isEmpty {
                        Section("Equipment") {
                            ForEach(equipment) { item in
                                Text(item.name)
                            }
                        }
                    }

                    if let notes = brew.notes, !notes.isEmpty {
                        Section("Notes") {
                            Text(notes)
                        }
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button("Edit") { showingEditForm = true }
                    }
                }
                .sheet(isPresented: $showingEditForm) {
                    NavigationStack {
                        BrewFormView(brew: brew)
                    }
                }
            }
        }
        .navigationTitle("Brew")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { subscribe() }
        .onDisappear { cancellable?.cancel() }
    }

    private func subscribe() {
        cancellable = convexClient.subscribe(
            to: "brewNotes:getBrewNoteById",
            with: ["id": brewNoteId],
            yielding: PopulatedBrewNote.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { _ in },
            receiveValue: { result in
                brew = result
                isLoading = false
            }
        )
    }

    private func formatDate(_ epochMs: Double) -> String {
        let date = Date(timeIntervalSince1970: epochMs / 1000)
        return date.formatted(date: .abbreviated, time: .omitted)
    }
}
