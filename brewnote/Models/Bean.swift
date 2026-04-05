//
//  Bean.swift
//  brewnote
//
//  Created by JD Penuliar on 3/17/26.
//

import Foundation
import ConvexMobile

struct Bean: Decodable, Identifiable, Hashable {
    let id: String
    var name: String
    var species: [Species]
    var countryOfOrigin: String
    var openFoodFactsId: String?
    var createdById: String
    @ConvexFloat var createdAt: Double

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case name, species, countryOfOrigin, openFoodFactsId, createdById, createdAt
    }

    static func == (lhs: Bean, rhs: Bean) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
