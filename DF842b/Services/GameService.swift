//
//  GameService.swift
//  DF842b
//
//  Created by IGOR on 27/01/2026.
//

import Foundation
import SwiftUI
import Combine

class GameService: ObservableObject {
    @Published var currentStep: Int = 0
    @Published var isGameActive: Bool = false
    @Published var hazards: [Hazard] = []
    @Published var dangerLevel: Double = 0.0
    @Published var canMove: Bool = true
    @Published var gameOver: Bool = false
    
    private var difficulty: Difficulty = .calm
    private var level: Int = 1
    private var timer: Timer?
    
    func startGame(difficulty: Difficulty, level: Int) {
        self.difficulty = difficulty
        self.level = level
        self.currentStep = 0
        self.dangerLevel = 0.0
        self.isGameActive = true
        self.canMove = true
        self.gameOver = false
        self.hazards = []
        
        // Generate initial hazards ahead
        generateHazards()
        
        // Generate a few more to have a good starting view
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            if self.isGameActive {
                self.generateHazards()
            }
        }
    }
    
    func stopGame() {
        isGameActive = false
        timer?.invalidate()
        timer = nil
    }
    
    func reset() {
        currentStep = 0
        dangerLevel = 0.0
        isGameActive = false
        canMove = true
        gameOver = false
        hazards = []
        timer?.invalidate()
        timer = nil
    }
    
    func moveForward() {
        guard canMove && isGameActive && !gameOver else { return }
        
        // Move to next step
        currentStep += 1
        
        // Increase danger level gradually
        let baseIncrease = 0.03
        let stepIncrease = Double(currentStep) * 0.008 * difficulty.speedMultiplier
        dangerLevel = min(1.0, dangerLevel + baseIncrease + stepIncrease)
        
        // Clean up hazards that are far behind (keep some for visual context)
        hazards.removeAll { $0.position < currentStep - 3 }
        
        // Check for hazards at current position BEFORE generating new ones
        checkHazards()
        
        // If game is over, don't generate new hazards
        guard !gameOver else { return }
        
        // Generate new hazards ahead if needed
        let hazardsAhead = hazards.filter { $0.position > currentStep }.count
        if hazardsAhead < 5 {
            generateHazards()
        }
        
        // Brief cooldown to prevent spam clicking
        canMove = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            if self.isGameActive && !self.gameOver {
                self.canMove = true
            }
        }
    }
    
    func secureProgress() -> Int {
        let depth = currentStep
        stopGame()
        awardRewardsAndRecord(depth: depth)
        return depth
    }
    
    private func awardRewardsAndRecord(depth: Int) {
        PersistenceService.shared.recordRun(depth: depth)
        
        // Award rewards based on depth (only if depth > 0)
        if depth >= 20 {
            PersistenceService.shared.addReward(.pathSigil, amount: 1)
        } else if depth >= 10 {
            PersistenceService.shared.addReward(.echoMark, amount: 1)
        } else if depth >= 5 {
            PersistenceService.shared.addReward(.stabilityFragment, amount: 1)
        }
    }
    
    private func generateHazards() {
        // Generate 1-3 hazards ahead
        let hazardCount = Int.random(in: 1...3)
        var attempts = 0
        let maxAttempts = 15
        
        for _ in 0..<hazardCount {
            attempts = 0
            var position: Int
            var isValid = false
            
            repeat {
                // Place hazards 2-12 steps ahead (closer for more challenge)
                let minDistance = difficulty == .calm ? 4 : (difficulty == .tense ? 3 : 2)
                let maxDistance = difficulty == .calm ? 12 : (difficulty == .tense ? 10 : 8)
                position = currentStep + Int.random(in: minDistance...maxDistance)
                attempts += 1
                
                // Check if position is valid (not too close to existing hazards or current position)
                isValid = !hazards.contains(where: { abs($0.position - position) <= 1 }) && position > currentStep
            } while !isValid && attempts < maxAttempts
            
            // Only add if we found a valid position
            if isValid {
                let type = HazardType.allCases.randomElement() ?? .crack
                let intensity = Double.random(in: 0.4...1.0) * difficulty.visualIntensity
                
                hazards.append(Hazard(
                    position: position,
                    type: type,
                    intensity: intensity
                ))
            }
        }
    }
    
    private func checkHazards() {
        // Check if current step has a hazard
        let activeHazards = hazards.filter { $0.position == currentStep }
        
        if !activeHazards.isEmpty {
            // Player hit a hazard - game over (no rewards for hitting hazards)
            canMove = false
            gameOver = true
            isGameActive = false
            
            // Record run immediately
            PersistenceService.shared.recordRun(depth: currentStep)
            
            // Stop game after brief delay for visual feedback
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.stopGame()
            }
        }
    }
}
