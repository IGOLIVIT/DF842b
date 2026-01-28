//
//  RewardsView.swift
//  DF842b
//
//  Created by IGOR on 27/01/2026.
//

import SwiftUI

struct RewardsView: View {
    let depth: Int
    let difficulty: Difficulty
    let level: Int
    let wasSecured: Bool // True if player secured, false if hit hazard
    var onDismiss: (() -> Void)? = nil
    
    @StateObject private var persistence = PersistenceService.shared
    @Environment(\.dismiss) var dismiss
    @State private var showRewards = false
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            
            VStack(spacing: 30) {
                Spacer()
                
                EmberSphere(dangerLevel: 0.2, size: 100)
                    .scaleEffect(showRewards ? 1.0 : 0.8)
                    .opacity(showRewards ? 1.0 : 0.5)
                
                VStack(spacing: 16) {
                    Text(wasSecured ? "Journey Complete" : "Hazard Encountered")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(wasSecured ? Theme.primaryAccent : Theme.secondaryAccent)
                    
                    Text("Depth Reached: \(depth)")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(Theme.primaryAccent.opacity(0.9))
                    
                    if !wasSecured {
                        Text("You encountered a hazard. Secure your progress to earn rewards.")
                            .font(.system(size: 16, weight: .regular))
                            .foregroundColor(Theme.primaryAccent.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                    }
                    
                    // Only show rewards if player secured progress
                    if wasSecured && depth >= 5 {
                        VStack(spacing: 12) {
                            if depth >= 5 {
                                RewardItem(type: .stabilityFragment, amount: depth >= 5 ? 1 : 0)
                            }
                            if depth >= 10 {
                                RewardItem(type: .echoMark, amount: depth >= 10 ? 1 : 0)
                            }
                            if depth >= 20 {
                                RewardItem(type: .pathSigil, amount: depth >= 20 ? 1 : 0)
                            }
                        }
                        .padding(.top, 20)
                    } else if wasSecured && depth < 5 {
                        Text("Reach depth 5 or more to earn rewards")
                            .font(.system(size: 14, weight: .regular))
                            .foregroundColor(Theme.primaryAccent.opacity(0.6))
                            .padding(.top, 10)
                    }
                }
                
                Spacer()
                
                CustomButton(title: "Continue", action: {
                    // Unlock next level if depth is significant and was secured
                    if wasSecured && depth >= 10 {
                        let nextLevel = level + 1
                        persistence.unlockLevel(nextLevel, for: difficulty)
                    }
                    onDismiss?()
                    dismiss()
                })
                .padding(.horizontal, 32)
                .padding(.bottom, 50)
            }
            .padding()
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                showRewards = true
            }
        }
        .interactiveDismissDisabled()
    }
}

struct RewardItem: View {
    let type: RewardType
    let amount: Int
    
    var body: some View {
        HStack {
            Text(type.rawValue)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Theme.primaryAccent)
            
            Spacer()
            
            Text("+\(amount)")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Theme.secondaryAccent)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Theme.primaryAccent.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Theme.primaryAccent.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    RewardsView(depth: 15, difficulty: .calm, level: 1, wasSecured: true)
}
