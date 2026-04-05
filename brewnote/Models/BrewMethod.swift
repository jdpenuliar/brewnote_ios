import Foundation
import ConvexMobile

struct BrewMethod: Decodable, Identifiable, Hashable {
    let id: String
    var name: String
    var description: String?
    var createdById: String
    @ConvexFloat var createdAt: Double

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, description, createdById, createdAt
    }

    static func == (lhs: BrewMethod, rhs: BrewMethod) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
