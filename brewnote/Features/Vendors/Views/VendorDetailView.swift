import SwiftUI
import Combine
import ConvexMobile

struct VendorDetailView: View {
    let vendorId: String
    @State private var vendor: PopulatedVendor?
    @State private var isLoading = true
    @State private var showingEditForm = false
    @State private var cancellable: AnyCancellable?

    var body: some View {
        Group {
            if isLoading {
                ProgressView()
            } else if let vendor {
                List {
                    Section("Details") {
                        LabeledContent("Name", value: vendor.name)

                        if let type = vendor.type {
                            LabeledContent("Type", value: type.capitalized)
                        }

                        if let url = vendor.url, !url.isEmpty {
                            LabeledContent("URL") {
                                if let link = URL(string: url) {
                                    Link(url, destination: link)
                                        .font(.body)
                                } else {
                                    Text(url)
                                }
                            }
                        }

                        LabeledContent("Added", value: formatDate(vendor.createdAt))
                    }

                    if let beans = vendor.beans, !beans.isEmpty {
                        Section("Linked Beans") {
                            ForEach(beans) { bean in
                                Text(bean.name)
                            }
                        }
                    }

                    if let equipment = vendor.equipment, !equipment.isEmpty {
                        Section("Linked Equipment") {
                            ForEach(equipment) { item in
                                Text(item.name)
                            }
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
                        VendorFormView(vendor: vendor)
                    }
                }
            }
        }
        .navigationTitle("Vendor")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { subscribe() }
        .onDisappear { cancellable?.cancel() }
    }

    private func subscribe() {
        cancellable = convexClient.subscribe(
            to: "vendors:getVendorById",
            with: ["id": vendorId],
            yielding: PopulatedVendor.self
        )
        .receive(on: DispatchQueue.main)
        .sink(
            receiveCompletion: { _ in },
            receiveValue: { result in
                vendor = result
                isLoading = false
            }
        )
    }

    private func formatDate(_ epochMs: Double) -> String {
        let date = Date(timeIntervalSince1970: epochMs / 1000)
        return date.formatted(date: .abbreviated, time: .omitted)
    }
}
