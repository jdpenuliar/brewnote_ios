//
//  CoffeeBeanGrind.swift
//  brewnote
//
//  Created by Assistant on 4/5/26.
//

import Foundation

enum CoffeeBeanGrind: String, CaseIterable, Identifiable, Hashable {
    case extraCoarse = "EXTRA_COARSE"
    case coarse = "COARSE"
    case mediumCoarse = "MEDIUM_COARSE"
    case medium = "MEDIUM"
    case mediumFine = "MEDIUM_FINE"
    case fine = "FINE"
    case extraFine = "EXTRA_FINE"
    case turkish = "TURKISH"
    
    var id: String { rawValue }
    
    var displayName: String {
        switch self {
        case .extraCoarse: return "Extra Coarse"
        case .coarse: return "Coarse"
        case .mediumCoarse: return "Medium-Coarse"
        case .medium: return "Medium"
        case .mediumFine: return "Medium-Fine"
        case .fine: return "Fine"
        case .extraFine: return "Extra Fine"
        case .turkish: return "Turkish"
        }
    }
}
