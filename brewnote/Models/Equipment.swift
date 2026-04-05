import Foundation
import ConvexMobile

struct Equipment: Decodable, Identifiable, Hashable {
    let id: String
    var name: String
    var brand: String?
    var createdById: String
    @ConvexFloat var createdAt: Double

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, brand, createdById, createdAt
    }

    static func == (lhs: Equipment, rhs: Equipment) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
