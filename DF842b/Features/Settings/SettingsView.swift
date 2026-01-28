//
//  SettingsView.swift
//  DF842b
//
//  Created by IGOR on 27/01/2026.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var persistence = PersistenceService.shared
    @State private var showResetConfirmation = false
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    Spacer(minLength: 20)
                    
                    EmberSphere(dangerLevel: 0.1, size: 70)
                        .padding(.bottom, 10)
                    
                    Text("Statistics")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(Theme.primaryAccent)
                    
                    VStack(spacing: 16) {
                        StatCard(title: "Total Runs", value: "\(persistence.progress.stats.totalRuns)")
                        StatCard(title: "Highest Level", value: "\(persistence.progress.stats.highestLevel)")
                        StatCard(title: "Average Depth", value: String(format: "%.1f", persistence.progress.stats.averageDepth))
                    }
                    .padding(.horizontal, 24)
                    
                    Text("Rewards")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(Theme.primaryAccent)
                        .padding(.top, 20)
                    
                    VStack(spacing: 12) {
                        RewardStatCard(
                            type: .stabilityFragment,
                            count: persistence.progress.rewards[.stabilityFragment] ?? 0
                        )
                        RewardStatCard(
                            type: .echoMark,
                            count: persistence.progress.rewards[.echoMark] ?? 0
                        )
                        RewardStatCard(
                            type: .pathSigil,
                            count: persistence.progress.rewards[.pathSigil] ?? 0
                        )
                    }
                    .padding(.horizontal, 24)
                    
                    CustomButton(
                        title: "Reset Progress",
                        action: {
                            showResetConfirmation = true
                        },
                        style: .danger
                    )
                    .padding(.horizontal, 32)
                    .padding(.top, 30)
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Reset Progress", isPresented: $showResetConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Reset", role: .destructive) {
                persistence.resetProgress()
            }
        } message: {
            Text("This will reset all your progress, statistics, and rewards. This action cannot be undone.")
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(Theme.primaryAccent.opacity(0.9))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(Theme.primaryAccent)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Theme.primaryBackground.opacity(0.5))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Theme.primaryAccent.opacity(0.3), lineWidth: 1)
        )
    }
}

struct RewardStatCard: View {
    let type: RewardType
    let count: Int
    
    var body: some View {
        HStack {
            Text(type.rawValue)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(Theme.primaryAccent.opacity(0.9))
            
            Spacer()
            
            Text("\(count)")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(Theme.secondaryAccent)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Theme.primaryAccent.opacity(0.1))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Theme.primaryAccent.opacity(0.2), lineWidth: 1)
        )
    }
}

#Preview("iPhone SE") {
    NavigationView {
        SettingsView()
    }
    .previewDevice("iPhone SE (3rd generation)")
}

#Preview("iPhone 15 Pro Max") {
    NavigationView {
        SettingsView()
    }
    .previewDevice("iPhone 15 Pro Max")
}

#Preview("iPad Air 11\"") {
    NavigationView {
        SettingsView()
    }
    .previewDevice("iPad Air (11-inch) (M3)")
}
