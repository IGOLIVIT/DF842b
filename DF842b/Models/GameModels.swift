//
//  GameModels.swift
//  DF842b
//
//  Created by IGOR on 27/01/2026.
//

import Foundation

enum Difficulty: String, CaseIterable, Codable {
    case calm = "Calm"
    case tense = "Tense"
    case relentless = "Relentless"
    
    var speedMultiplier: Double {
        switch self {
        case .calm: return 0.7
        case .tense: return 1.0
        case .relentless: return 1.5
        }
    }
    
    var reactionWindow: Double {
        switch self {
        case .calm: return 2.0
        case .tense: return 1.2
        case .relentless: return 0.8
        }
    }
    
    var visualIntensity: Double {
        switch self {
        case .calm: return 0.5
        case .tense: return 1.0
        case .relentless: return 1.5
        }
    }
}

enum LocationTheme: String, CaseIterable {
    case charredPassages = "Charred Passages"
    case obsidianBridges = "Obsidian Bridges"
    case fallingDepths = "Falling Depths"
    case moltenCorridors = "Molten Corridors"
    
    static func themeForLevel(_ level: Int) -> LocationTheme {
        let index = (level - 1) / 5
        let themes = LocationTheme.allCases
        return themes[index % themes.count]
    }
}

enum RewardType: String, Codable {
    case stabilityFragment = "Stability Fragment"
    case echoMark = "Echo Mark"
    case pathSigil = "Path Sigil"
}

struct GameStats: Codable {
    var totalRuns: Int = 0
    var highestLevel: Int = 0
    var averageDepth: Double = 0.0
    var totalDepth: Double = 0.0
    
    mutating func recordRun(depth: Int) {
        totalRuns += 1
        totalDepth += Double(depth)
        averageDepth = totalDepth / Double(totalRuns)
        if depth > highestLevel {
            highestLevel = depth
        }
    }
}

struct GameProgress: Codable {
    var unlockedLevels: [Difficulty: Int] = [
        .calm: 1,
        .tense: 1,
        .relentless: 1
    ]
    var rewards: [RewardType: Int] = [
        .stabilityFragment: 0,
        .echoMark: 0,
        .pathSigil: 0
    ]
    var stats = GameStats()
}

struct GameState {
    var currentDifficulty: Difficulty = .calm
    var currentLevel: Int = 1
    var currentStep: Int = 0
    var isGameActive: Bool = false
    var hasCompletedOnboarding: Bool = false
}

struct Hazard {
    var position: Int
    var type: HazardType
    var intensity: Double
}

enum HazardType: CaseIterable {
    case crack
    case heatWave
    case collapsingTile
}
