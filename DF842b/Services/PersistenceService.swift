//
//  PersistenceService.swift
//  DF842b
//
//  Created by IGOR on 27/01/2026.
//

import Foundation
import Combine

class PersistenceService: ObservableObject {
    static let shared = PersistenceService()
    
    private let progressKey = "ashbound_path_progress"
    private let onboardingKey = "ashbound_path_onboarding"
    
    @Published var progress: GameProgress = GameProgress()
    @Published var hasCompletedOnboarding: Bool = false
    
    private init() {
        loadProgress()
        loadOnboarding()
    }
    
    func loadProgress() {
        if let data = UserDefaults.standard.data(forKey: progressKey),
           let decoded = try? JSONDecoder().decode(GameProgress.self, from: data) {
            progress = decoded
        }
    }
    
    func saveProgress() {
        if let encoded = try? JSONEncoder().encode(progress) {
            UserDefaults.standard.set(encoded, forKey: progressKey)
        }
    }
    
    func loadOnboarding() {
        hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
    }
    
    func completeOnboarding() {
        hasCompletedOnboarding = true
        UserDefaults.standard.set(true, forKey: onboardingKey)
    }
    
    func resetProgress() {
        progress = GameProgress()
        saveProgress()
    }
    
    func unlockLevel(_ level: Int, for difficulty: Difficulty) {
        if level > (progress.unlockedLevels[difficulty] ?? 1) {
            progress.unlockedLevels[difficulty] = level
            saveProgress()
        }
    }
    
    func addReward(_ type: RewardType, amount: Int = 1) {
        progress.rewards[type, default: 0] += amount
        saveProgress()
    }
    
    func recordRun(depth: Int) {
        progress.stats.recordRun(depth: depth)
        saveProgress()
    }
}
