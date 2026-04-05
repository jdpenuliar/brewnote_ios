//
//  Enums.swift
//  brewnote
//
//  Created by JD Penuliar on 3/17/26.
//

import Foundation

enum Species: String, Codable, CaseIterable, Identifiable {
    var id: Self { self }
    case arabica = "ARABICA"
    case robusta = "ROBUSTA"
    case liberica = "LIBERICA"
    case excelsa = "EXCELSA"

    var displayName: String {
        switch self {
        case .arabica: "Arabica"
        case .robusta: "Robusta"
        case .liberica: "Liberica"
        case .excelsa: "Excelsa"
        }
    }
}

enum Roast: String, Codable, CaseIterable, Identifiable {
    var id: Self { self }
    case light = "LIGHT"
    case mediumLight = "MEDIUM_LIGHT"
    case medium = "MEDIUM"
    case mediumDark = "MEDIUM_DARK"
    case dark = "DARK"

    var displayName: String {
        switch self {
        case .light: "Light"
        case .mediumLight: "Medium Light"
        case .medium: "Medium"
        case .mediumDark: "Medium Dark"
        case .dark: "Dark"
        }
    }
}

enum WeightType: String, Codable, CaseIterable, Identifiable {
    var id: Self { self }
    case grams = "GRAMS"
    case ounces = "OUNCES"

    var displayName: String {
        switch self {
        case .grams: "g"
        case .ounces: "oz"
        }
    }
}

enum TemperatureType: String, Codable, CaseIterable, Identifiable {
    var id: Self { self }
    case celsius = "CELSIUS"
    case fahrenheit = "FAHRENHEIT"

    var displayName: String {
        switch self {
        case .celsius: "°C"
        case .fahrenheit: "°F"
        }
    }
}

enum VendorType: String, Codable, CaseIterable, Identifiable {
    var id: Self { self }
    case online = "ONLINE"
    case local = "LOCAL"
    case user = "USER"

    var displayName: String {
        switch self {
        case .online: "Online"
        case .local: "Local"
        case .user: "User"
        }
    }
}
