import Foundation
import ConvexMobile

// MARK: - Populated BrewNote (from getRecentBrewNotes / getBrewNoteById)

struct PopulatedBrewNote: Decodable, Identifiable, Hashable {
    let id: String
    var brewMethodId: String?
    var brewMethodDoc: BrewMethod?
    @OptionalConvexInt var grindSize: Int?
    var roast: String?
    @OptionalConvexFloat var beansWeight: Double?
    var beansWeightType: String?
    @OptionalConvexInt var brewTime: Int?
    @OptionalConvexFloat var brewTemperature: Double?
    var brewTemperatureType: String?
    var waterToGrindRatio: String?
    @OptionalConvexInt var rating: Int?
    var notes: String?
    @OptionalConvexFloat var roastDate: Double?
    var beans: [Bean]?
    var equipment: [Equipment]?
    var createdById: String
    @ConvexFloat var createdAt: Double

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case brewMethodId, brewMethodDoc, grindSize, roast
        case beansWeight, beansWeightType, brewTime
        case brewTemperature, brewTemperatureType
        case waterToGrindRatio, rating, notes, roastDate
        case beans, equipment, createdById, createdAt
    }

    static func == (lhs: PopulatedBrewNote, rhs: PopulatedBrewNote) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - Populated BeanNote (from getRecentBeanNotes / getBeanNoteById)

struct PopulatedBeanNote: Decodable, Identifiable, Hashable {
    let id: String
    var title: String
    @OptionalConvexFloat var roastDate: Double?
    var tastingNotes: String?
    @OptionalConvexFloat var price: Double?
    var currency: String?
    @OptionalConvexInt var personalRating: Int?
    var beans: [Bean]?
    var createdById: String
    @ConvexFloat var createdAt: Double

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case title, roastDate, tastingNotes, price, currency
        case personalRating, beans, createdById, createdAt
    }

    static func == (lhs: PopulatedBeanNote, rhs: PopulatedBeanNote) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - Populated Vendor (from getRecentVendors / getVendorById)

struct PopulatedVendor: Decodable, Identifiable, Hashable {
    let id: String
    var name: String
    var type: String?
    var url: String?
    var beans: [Bean]?
    var equipment: [Equipment]?
    var createdById: String
    @ConvexFloat var createdAt: Double

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, type, url, beans, equipment, createdById, createdAt
    }

    static func == (lhs: PopulatedVendor, rhs: PopulatedVendor) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - Populated Equipment (from getRecentEquipments / getEquipmentById)

struct PopulatedEquipment: Decodable, Identifiable, Hashable {
    let id: String
    var name: String
    var brand: String?
    var vendors: [Vendor]?
    var createdById: String
    @ConvexFloat var createdAt: Double

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, brand, vendors, createdById, createdAt
    }

    static func == (lhs: PopulatedEquipment, rhs: PopulatedEquipment) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - Pagination

struct PaginationResult<T: Decodable>: Decodable {
    let page: [T]
    let continueCursor: String?
    let isDone: Bool
    
    enum CodingKeys: String, CodingKey {
        case page
        case continueCursor
        case isDone
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        page = try container.decode([T].self, forKey: .page)
        continueCursor = try container.decodeIfPresent(String.self, forKey: .continueCursor)
        isDone = try container.decode(Bool.self, forKey: .isDone)
    }
}

// MARK: - Home Stats

struct HomeStats: Decodable {
    @ConvexInt var brewsThisWeek: Int
    var topBrewMethod: String?
}
