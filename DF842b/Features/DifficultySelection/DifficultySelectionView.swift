//
//  DifficultySelectionView.swift
//  DF842b
//
//  Created by IGOR on 27/01/2026.
//

import SwiftUI

struct DifficultySelectionView: View {
    @StateObject private var persistence = PersistenceService.shared
    @State private var selectedDifficulty: Difficulty?
    @State private var navigateToGame = false
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    Spacer(minLength: 40)
                    
                    EmberSphere(dangerLevel: 0.1, size: 80)
                        .padding(.bottom, 20)
                    
                    Text("Choose Your Path")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(Theme.primaryAccent)
                        .multilineTextAlignment(.center)
                    
                    VStack(spacing: 20) {
                        ForEach(Difficulty.allCases, id: \.self) { difficulty in
                            DifficultyCard(
                                difficulty: difficulty,
                                isSelected: selectedDifficulty == difficulty,
                                unlockedLevel: persistence.progress.unlockedLevels[difficulty] ?? 1
                            ) {
                                selectedDifficulty = difficulty
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    
                    if let difficulty = selectedDifficulty {
                        let unlockedLevel = persistence.progress.unlockedLevels[difficulty] ?? 1
                        CustomButton(title: "Begin", action: {
                            navigateToGame = true
                        })
                        .padding(.horizontal, 32)
                        .padding(.top, 20)
                        
                        NavigationLink(
                            destination: GameView(difficulty: difficulty, level: unlockedLevel),
                            isActive: $navigateToGame
                        ) {
                            EmptyView()
                        }
                    }
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink(destination: SettingsView()) {
                    Image(systemName: "gearshape.fill")
                        .foregroundColor(Theme.primaryAccent)
                }
            }
        }
    }
}

struct DifficultyCard: View {
    let difficulty: Difficulty
    let isSelected: Bool
    let unlockedLevel: Int
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(difficulty.rawValue)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(Theme.primaryAccent)
                    
                    Spacer()
                    
                    Text("Level \(unlockedLevel)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Theme.primaryAccent.opacity(0.7))
                }
                
                Text(difficultyDescription)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(Theme.primaryAccent.opacity(0.8))
                    .multilineTextAlignment(.leading)
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(isSelected ? Theme.primaryAccent.opacity(0.15) : Theme.primaryBackground.opacity(0.5))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        isSelected ? Theme.primaryAccent : Theme.primaryAccent.opacity(0.3),
                        lineWidth: isSelected ? 3 : 1
                    )
            )
        }
    }
    
    private var difficultyDescription: String {
        switch difficulty {
        case .calm:
            return "Gentle pace, longer reaction windows. Perfect for learning."
        case .tense:
            return "Balanced challenge. Steady tension and clear decisions."
        case .relentless:
            return "Maximum intensity. Quick reactions required."
        }
    }
}

#Preview("iPhone SE") {
    NavigationView {
        DifficultySelectionView()
    }
    .previewDevice("iPhone SE (3rd generation)")
}

#Preview("iPhone 15 Pro Max") {
    NavigationView {
        DifficultySelectionView()
    }
    .previewDevice("iPhone 15 Pro Max")
}

#Preview("iPad Air 11\"") {
    NavigationView {
        DifficultySelectionView()
    }
    .previewDevice("iPad Air (11-inch) (M3)")
}
