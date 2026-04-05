//
//  AppTheme.swift
//  brewnote
//
//  Created by JD Penuliar on 3/17/26.
//

import SwiftUI

enum AppTheme {
    // MARK: - Colors
    // Warm coffee-inspired palette
    private static let espresso = Color(red: 0.26, green: 0.19, blue: 0.16) // #432F28
//    private static let coffeeBrown = Color(red: 0.40, green: 0.28, blue: 0.22) // #664738
    static let coffeeBrown = Color(red: 111/255, green: 78/255, blue: 55/255)  // #6F4E37
    private static let cream = Color(red: 0.97, green: 0.95, blue: 0.92) // #F8F3EB
    private static let lightCream = Color(red: 0.99, green: 0.98, blue: 0.96) // #FDFAF5
    private static let cappuccino = Color(red: 0.82, green: 0.76, blue: 0.69) // #D1C2B0
    private static let latte = Color(red: 0.91, green: 0.87, blue: 0.82) // #E8DED1
    
    // MARK: - Text
    static let primaryText = espresso
    static let secondaryText = coffeeBrown
    static let tertiaryText = cappuccino

    // MARK: - Backgrounds
    static let background = lightCream
    static let cardBackground = cream
    static let groupedBackground = latte

    // MARK: - Borders & Fills
    static let separator = cappuccino
    static let fill = latte
    static let secondaryFill = Color(red: 0.94, green: 0.91, blue: 0.87) // slightly darker latte

    // MARK: - Semantic
    static let accent = coffeeBrown
    static let destructive = Color(red: 0.78, green: 0.24, blue: 0.20) // warm red

    // MARK: - Dimensions
    static let cardCornerRadius: CGFloat = 12
    static let buttonCornerRadius: CGFloat = 10
    static let inputCornerRadius: CGFloat = 8
    static let defaultPadding: CGFloat = 16
    static let compactPadding: CGFloat = 8
}
