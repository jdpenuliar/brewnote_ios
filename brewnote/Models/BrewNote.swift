//
//  BrewNote.swift
//  brewnote
//
//  Created by JD Penuliar on 3/17/26.
//

import Foundation
import ConvexMobile

struct BrewNote: Decodable, Identifiable, Hashable {
    let id: String
    var brewMethodId: String?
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
    var createdById: String
    @ConvexFloat var createdAt: Double

    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case brewMethodId, grindSize, roast, beansWeight, beansWeightType
        case brewTime, brewTemperature, brewTemperatureType
        case waterToGrindRatio, rating, notes, roastDate
        case createdById, createdAt
    }

    static func == (lhs: BrewNote, rhs: BrewNote) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
