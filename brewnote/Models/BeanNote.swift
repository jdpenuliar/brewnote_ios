import Foundation
import ConvexMobile

struct BeanNote: Decodable, Identifiable, Hashable {
    let id: String
    var title: String
    @OptionalConvexFloat var roastDate: Double?
    var tastingNotes: String?
    @OptionalConvexFloat var price: Double?
    var currency: String?
    @OptionalConvexInt var personalRating: Int?
    var createdById: String
    @ConvexFloat var createdAt: Double

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case title, roastDate, tastingNotes, price, currency
        case personalRating, createdById, createdAt
    }

    static func == (lhs: BeanNote, rhs: BeanNote) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
