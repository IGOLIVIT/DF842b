//
//  ContentView.swift
//  DF842b
//
//  Created by IGOR on 27/01/2026.
//

import SwiftUI

struct ContentView: View {
    @ObservedObject private var persistence = PersistenceService.shared
    
    var body: some View {
        NavigationView {
            Group {
                if persistence.hasCompletedOnboarding {
                    DifficultySelectionView()
                } else {
                    OnboardingView()
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

#Preview("iPhone SE") {
    ContentView()
        .previewDevice("iPhone SE (3rd generation)")
}

#Preview("iPhone 15 Pro Max") {
    ContentView()
        .previewDevice("iPhone 15 Pro Max")
}

#Preview("iPad Air 11\"") {
    ContentView()
        .previewDevice("iPad Air (11-inch) (M3)")
}
