//
//  Theme.swift
//  DF842b
//
//  Created by IGOR on 27/01/2026.
//

import SwiftUI

struct Theme {
    static let primaryBackground = Color("PrimaryBackground")
    static let primaryAccent = Color("PrimaryAccent")
    static let secondaryAccent = Color("SecondaryAccent")
    
    // Derived shades
    static let backgroundGradient = LinearGradient(
        colors: [
            primaryBackground,
            primaryBackground.opacity(0.8)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let accentGradient = LinearGradient(
        colors: [
            primaryAccent,
            primaryAccent.opacity(0.7)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
