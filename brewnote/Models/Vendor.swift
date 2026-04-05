import Foundation
import ConvexMobile

struct Vendor: Decodable, Identifiable, Hashable {
    let id: String
    var name: String
    var type: String?
    var url: String?
    var createdById: String
    @ConvexFloat var createdAt: Double

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, type, url, createdById, createdAt
    }

    static func == (lhs: Vendor, rhs: Vendor) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
