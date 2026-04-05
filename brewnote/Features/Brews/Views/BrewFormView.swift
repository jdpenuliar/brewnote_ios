import SwiftUI
import Combine
import ConvexMobile

struct BrewFormView: View {
    @Environment(\.dismiss) private var dismiss

    let editingBrew: PopulatedBrewNote?

    // Brew Method
    @State private var selectedBrewMethodId: String?
    @State private var selectedBrewMethodName: String = ""
    @State private var brewMethodSearchText = ""

    // Core fields
    @State private var rating: Int = 0
    @State private var grindSizeType: GrindSizeType = .none
    @State private var customGrindSize: String = ""
    @State private var presetGrind: CoffeeBeanGrind?
    @State private var roast: Roast?
    @State private var beansWeight = ""
    @State private var beansWeightType: WeightType = .grams
    @State private var brewTemperature = ""
    @State private var brewTemperatureType: TemperatureType = .fahrenheit
    @State private var brewTimeSeconds = ""
    @State private var waterToGrindRatio = ""
    @State private var notes = ""
    
    enum GrindSizeType {
        case none, preset, custom
    }

    // Pickers
    @State private var selectedBeanIds: [String] = []
    @State private var selectedEquipmentIds: [String] = []
    @State private var showingBeanPicker = false
    @State private var showingEquipmentPicker = false

    // Picker data
    @State private var availableBeans: [Bean] = []
    @State private var availableEquipment: [Equipment] = []
    @State private var availableBrewMethods: [BrewMethod] = []

    @State private var isSaving = false
    @State private var cancellables = Set<AnyCancellable>()

    var isEditing: Bool { editingBrew != nil }

    private let presetMethods = ["Espresso", "V60", "Aeropress", "Chemex", "French Press", "Moka Pot", "Cold Brew"]

    init(brew: PopulatedBrewNote? = nil) {
        self.editingBrew = brew
    }

    var body: some View {
        Form {
            // MARK: - Brew Method
            Section("Brew Method") {
                if let name = selectedBrewMethodName.isEmpty ? nil : selectedBrewMethodName {
                    HStack {
                        Text(name)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(AppTheme.primaryText)
                            .foregroundStyle(AppTheme.background)
                            .clipShape(Capsule())
                        Spacer()
                        Button { clearBrewMethod() } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(AppTheme.secondaryText)
                        }
                    }
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(presetMethods, id: \.self) { method in
                                Text(method)
                                    .font(.subheadline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(AppTheme.secondaryFill)
                                    .clipShape(Capsule())
                                    .onTapGesture { selectBrewMethod(name: method) }
                            }
                        }
                    }

                    TextField("Search or enter method name", text: $brewMethodSearchText)
                        .onSubmit {
                            if !brewMethodSearchText.isEmpty {
                                selectBrewMethod(name: brewMethodSearchText)
                            }
                        }

                    if !brewMethodSearchText.isEmpty {
                        let matches = availableBrewMethods.filter {
                            $0.name.localizedCaseInsensitiveContains(brewMethodSearchText)
                        }
                        ForEach(matches) { method in
                            Button(method.name) {
                                selectedBrewMethodId = method.id
                                selectedBrewMethodName = method.name
                                brewMethodSearchText = ""
                            }
                        }
                    }
                }
            }

            // MARK: - Beans
            Section("Beans") {
                Button { showingBeanPicker = true } label: {
                    HStack {
                        Text("Select Beans")
                        Spacer()
                        Text("\(selectedBeanIds.count) selected")
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
                .tint(AppTheme.primaryText)
                
                // Display selected beans
                if !selectedBeanIds.isEmpty {
                    ForEach(selectedBeans, id: \.id) { bean in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(bean.name)
                                    .font(.body)
                                Text(bean.countryOfOrigin)
                                    .font(.caption)
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                            Spacer()
                            Button {
                                selectedBeanIds.removeAll { $0 == bean.id }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                        }
                    }
                }
            }

            // MARK: - Rating
            Section("Rating") {
                RatingView(rating: $rating)
            }

            // MARK: - Grind Size
            Section("Grind Size") {
                Picker("Grind Type", selection: $grindSizeType) {
                    Text("None").tag(GrindSizeType.none)
                    Text("Preset").tag(GrindSizeType.preset)
                    Text("Custom (1-500)").tag(GrindSizeType.custom)
                }
                .pickerStyle(.segmented)
                
                if grindSizeType == .preset {
                    PillSelector(
                        title: "Grind Level",
                        selection: $presetGrind,
                        displayName: \.displayName
                    )
                } else if grindSizeType == .custom {
                    HStack {
                        TextField("Enter grind size (1-500)", text: $customGrindSize)
                            .keyboardType(.numberPad)
                        if !customGrindSize.isEmpty {
                            Button {
                                customGrindSize = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                        }
                    }
                    if let value = Int(customGrindSize), value > 500 {
                        Text("Maximum value is 500")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
            }

            // MARK: - Roast
            Section("Roast") {
                PillSelector(
                    title: "Roast Level",
                    selection: $roast,
                    displayName: \.displayName
                )
            }

            // MARK: - Measurements
            Section("Measurements") {
                HStack {
                    TextField("Dose", text: $beansWeight)
                        .keyboardType(.decimalPad)
                    Picker("Unit", selection: $beansWeightType) {
                        ForEach(WeightType.allCases) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 100)
                }

                HStack {
                    TextField("Temperature", text: $brewTemperature)
                        .keyboardType(.decimalPad)
                    Picker("Unit", selection: $brewTemperatureType) {
                        ForEach(TemperatureType.allCases) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 100)
                }

                TextField("Brew Time (seconds)", text: $brewTimeSeconds)
                    .keyboardType(.numberPad)

                TextField("Water:Grind Ratio (e.g. 15:1)", text: $waterToGrindRatio)
            }

            // MARK: - Equipment
            Section("Equipment") {
                Button { showingEquipmentPicker = true } label: {
                    HStack {
                        Text("Select Equipment")
                        Spacer()
                        Text("\(selectedEquipmentIds.count) selected")
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
                .tint(AppTheme.primaryText)
                
                // Display selected equipment
                if !selectedEquipmentIds.isEmpty {
                    ForEach(selectedEquipmentItems, id: \.id) { equipment in
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(equipment.name)
                                    .font(.body)
                                if let brand = equipment.brand, !brand.isEmpty {
                                    Text(brand)
                                        .font(.caption)
                                        .foregroundStyle(AppTheme.secondaryText)
                                }
                            }
                            Spacer()
                            Button {
                                selectedEquipmentIds.removeAll { $0 == equipment.id }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(AppTheme.secondaryText)
                            }
                        }
                    }
                }
            }

            // MARK: - Notes
            Section("Notes") {
                TextEditor(text: $notes)
                    .frame(minHeight: 80)
            }
        }
        .navigationTitle(isEditing ? "Edit Brew" : "New Brew")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(isEditing ? "Save" : "Add") { save() }
                    .disabled(isSaving)
            }
        }
        .sheet(isPresented: $showingBeanPicker) {
            SearchablePicker(
                title: "Beans",
                items: availableBeans,
                selectedIds: $selectedBeanIds,
                idKeyPath: \.id,
                displayName: \.name,
                subtitle: { $0.countryOfOrigin }
            )
        }
        .sheet(isPresented: $showingEquipmentPicker) {
            SearchablePicker(
                title: "Equipment",
                items: availableEquipment,
                selectedIds: $selectedEquipmentIds,
                idKeyPath: \.id,
                displayName: \.name,
                subtitle: { $0.brand ?? "" }
            )
        }
        .onAppear {
            loadPickerData()
            prefillIfEditing()
        }
    }
    
    // MARK: - Computed Properties
    
    private var selectedBeans: [Bean] {
        availableBeans.filter { selectedBeanIds.contains($0.id) }
    }
    
    private var selectedEquipmentItems: [Equipment] {
        availableEquipment.filter { selectedEquipmentIds.contains($0.id) }
    }

    private func clearBrewMethod() {
        selectedBrewMethodId = nil
        selectedBrewMethodName = ""
    }

    private func selectBrewMethod(name: String) {
        selectedBrewMethodName = name
        brewMethodSearchText = ""
        // Check if method already exists
        if let existing = availableBrewMethods.first(where: {
            $0.name.lowercased() == name.lowercased()
        }) {
            selectedBrewMethodId = existing.id
        } else {
            selectedBrewMethodId = nil // Will be created on save
        }
    }

    private func prefillIfEditing() {
        guard let brew = editingBrew else { return }
        if let method = brew.brewMethodDoc {
            selectedBrewMethodId = method.id
            selectedBrewMethodName = method.name
        }
        rating = brew.rating ?? 0
        
        // Handle grind size - check if it's a preset or custom number
        if let gs = brew.grindSize {
            customGrindSize = String(Int(gs))
            grindSizeType = .custom
        }
        
        if let r = brew.roast { roast = Roast(rawValue: r) }
        if let w = brew.beansWeight { beansWeight = String(w) }
        if let wt = brew.beansWeightType, let wType = WeightType(rawValue: wt) { beansWeightType = wType }
        if let temp = brew.brewTemperature { brewTemperature = String(temp) }
        if let tt = brew.brewTemperatureType, let tType = TemperatureType(rawValue: tt) { brewTemperatureType = tType }
        if let bt = brew.brewTime { brewTimeSeconds = String(Int(bt)) }
        waterToGrindRatio = brew.waterToGrindRatio ?? ""
        notes = brew.notes ?? ""
        selectedBeanIds = brew.beans?.map(\.id) ?? []
        selectedEquipmentIds = brew.equipment?.map(\.id) ?? []
    }

    private func loadPickerData() {
        convexClient.subscribe(
            to: "beans:getRecentBeans",
            with: ["paginationOpts": ["numItems": 100.0, "cursor": nil] as [String: ConvexEncodable?]],
            yielding: PaginationResult<Bean>.self
        )
        .receive(on: DispatchQueue.main)
        .sink(receiveCompletion: { _ in }, receiveValue: { result in availableBeans = result.page })
        .store(in: &cancellables)

        convexClient.subscribe(
            to: "equipments:getRecentEquipments",
            with: ["paginationOpts": ["numItems": 100.0, "cursor": nil] as [String: ConvexEncodable?]],
            yielding: PaginationResult<PopulatedEquipment>.self
        )
        .receive(on: DispatchQueue.main)
        .sink(receiveCompletion: { _ in }, receiveValue: { result in
            availableEquipment = result.page.map { Equipment(id: $0.id, name: $0.name, brand: $0.brand, createdById: $0.createdById, createdAt: $0.createdAt) }
        })
        .store(in: &cancellables)

        convexClient.subscribe(
            to: "brewMethods:getRecentBrewMethods",
            with: ["paginationOpts": ["numItems": 100.0, "cursor": nil] as [String: ConvexEncodable?]],
            yielding: PaginationResult<BrewMethod>.self
        )
        .receive(on: DispatchQueue.main)
        .sink(receiveCompletion: { _ in }, receiveValue: { result in availableBrewMethods = result.page })
        .store(in: &cancellables)
    }

    private func save() {
        isSaving = true

        Task {
            do {
                // Logger placeholder: add mutation start logging here, e.g. Datadog.
                
                // Resolve brew method: create if new
                var brewMethodId = selectedBrewMethodId
                if brewMethodId == nil && !selectedBrewMethodName.isEmpty {
                    // Logger placeholder: add dependent mutation start logging here, e.g. Datadog.
                    let result: String = try await convexClient.mutation(
                        "brewMethods:upsertBrewMethod",
                        with: ["name": selectedBrewMethodName]
                    )
                    brewMethodId = result
                    // Logger placeholder: add dependent mutation success logging here, e.g. Datadog.
                }

                var args: [String: ConvexEncodable?] = [:]
                if let bmId = brewMethodId { args["brewMethodId"] = bmId }
                if rating > 0 { args["rating"] = Double(rating) }
                
                // Handle grind size based on type
                if grindSizeType == .custom, let grindValue = Double(customGrindSize), grindValue > 0 && grindValue <= 500 {
                    args["grindSize"] = grindValue
                } else if grindSizeType == .preset, let preset = presetGrind {
                    args["grind"] = preset.rawValue
                }
                
                if let roast { args["roast"] = roast.rawValue }
                if let weight = Double(beansWeight) {
                    args["beansWeight"] = weight
                    args["beansWeightType"] = beansWeightType.rawValue
                }
                if let temp = Double(brewTemperature) {
                    args["brewTemperature"] = temp
                    args["brewTemperatureType"] = brewTemperatureType.rawValue
                }
                if let seconds = Double(brewTimeSeconds), seconds > 0 { args["brewTime"] = seconds }
                if !waterToGrindRatio.isEmpty { args["waterToGrindRatio"] = waterToGrindRatio }
                if !notes.isEmpty { args["notes"] = notes }
                if !selectedBeanIds.isEmpty { args["beanIds"] = selectedBeanIds as [ConvexEncodable?] }
                if !selectedEquipmentIds.isEmpty { args["equipmentIds"] = selectedEquipmentIds as [ConvexEncodable?] }
                if let existing = editingBrew { args["id"] = existing.id }

                // Logger placeholder: add mutation payload logging here, e.g. Datadog.
                try await convexClient.mutation("brewNotes:upsertBrewNote", with: args)
                // Logger placeholder: add mutation success logging here, e.g. Datadog.
                isSaving = false
                dismiss()
            } catch {
                // Logger placeholder: add mutation error logging here, e.g. Datadog.
                _ = error
                isSaving = false
            }
        }
    }
}
