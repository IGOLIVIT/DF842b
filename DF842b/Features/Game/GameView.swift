//
//  GameView.swift
//  DF842b
//
//  Created by IGOR on 27/01/2026.
//

import SwiftUI

struct GameView: View {
    let difficulty: Difficulty
    let level: Int
    
    @StateObject private var gameService = GameService()
    @StateObject private var persistence = PersistenceService.shared
    @State private var showRewards = false
    @State private var finalDepth = 0
    @State private var gameEnded = false
    @State private var shouldDismiss = false
    @State private var wasSecured = false // Track if player secured or hit hazard
    @State private var showHint = true // Show hint on first appearance
    @Environment(\.dismiss) var dismiss
    
    private var theme: LocationTheme {
        LocationTheme.themeForLevel(level)
    }
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Text("Step \(gameService.currentStep)")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Theme.primaryAccent)
                            
                            if let nextHazard = gameService.hazards.first(where: { $0.position > gameService.currentStep }) {
                                let stepsToHazard = nextHazard.position - gameService.currentStep
                                if stepsToHazard == 1 {
                                    // Next step is a hazard!
                                    HStack(spacing: 4) {
                                        Image(systemName: "exclamationmark.triangle.fill")
                                        Text("STOP! Next step is DANGEROUS")
                                    }
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(Theme.secondaryAccent)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Theme.secondaryAccent.opacity(0.2))
                                    .cornerRadius(6)
                                } else {
                                    Text("→ Hazard in \(stepsToHazard) steps")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(Theme.secondaryAccent)
                                }
                            }
                        }
                        
                        HStack(spacing: 8) {
                            // Danger level with visual indicator
                            Text("Danger:")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(Theme.primaryAccent.opacity(0.8))
                            
                            Text("\(Int(gameService.dangerLevel * 100))%")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(
                                    gameService.dangerLevel > 0.7 ? Theme.secondaryAccent : Theme.primaryAccent
                                )
                            
                            // Visual danger bar
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Rectangle()
                                        .fill(Theme.primaryAccent.opacity(0.2))
                                        .frame(height: 4)
                                    
                                    Rectangle()
                                        .fill(
                                            gameService.dangerLevel > 0.7 ? Theme.secondaryAccent : Theme.primaryAccent
                                        )
                                        .frame(width: geo.size.width * gameService.dangerLevel, height: 4)
                                }
                            }
                            .frame(width: 60, height: 4)
                        }
                        
                        if gameService.currentStep == 0 {
                            Text("Tap 'Start Journey' to begin")
                                .font(.system(size: 12, weight: .regular))
                                .foregroundColor(Theme.primaryAccent.opacity(0.6))
                        }
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        finalDepth = gameService.secureProgress()
                        wasSecured = true
                        gameEnded = true
                        showRewards = true
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.shield.fill")
                            Text("Secure Progress")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Theme.primaryBackground)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                        .background(
                            // Highlight if next step is dangerous
                            nextStepIsHazard ? 
                                LinearGradient(
                                    colors: [Theme.secondaryAccent, Theme.secondaryAccent.opacity(0.8)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ) :
                                Theme.accentGradient
                        )
                        .cornerRadius(8)
                        .shadow(
                            color: nextStepIsHazard ? Theme.secondaryAccent.opacity(0.5) : Theme.primaryAccent.opacity(0.3),
                            radius: nextStepIsHazard ? 8 : 4,
                            x: 0,
                            y: nextStepIsHazard ? 4 : 2
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(
                                    nextStepIsHazard ? Theme.secondaryAccent : Color.clear,
                                    lineWidth: nextStepIsHazard ? 2 : 0
                                )
                        )
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                // Game Area
                GeometryReader { geometry in
                    let platformWidth: CGFloat = 80
                    let platformSpacing: CGFloat = 12
                    let platformCenterX = geometry.size.width / 2
                    let platformY = geometry.size.height * 0.6
                    
                    ZStack {
                        // Background path line
                        Rectangle()
                            .fill(Theme.primaryAccent.opacity(0.15))
                            .frame(height: 3)
                            .offset(y: platformY)
                        
                        // Platforms Container
                        ScrollViewReader { proxy in
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: platformSpacing) {
                                    // Add padding to center first platform
                                    Spacer()
                                        .frame(width: platformCenterX - platformWidth / 2)
                                    
                                    ForEach(0..<max(30, gameService.currentStep + 15), id: \.self) { step in
                                        ZStack(alignment: .top) {
                                            VStack(spacing: 0) {
                                                // Platform
                                                PlatformView(
                                                    step: step,
                                                    isActive: step == gameService.currentStep,
                                                    hasHazard: hasHazard(at: step),
                                                    hazardType: hazardType(at: step),
                                                    theme: theme
                                                )
                                                .frame(width: platformWidth, height: 50)
                                                
                                                // Step number below platform
                                                Text("\(step)")
                                                    .font(.system(size: 10, weight: .medium))
                                                    .foregroundColor(
                                                        step == gameService.currentStep ? Theme.primaryAccent : Theme.primaryAccent.opacity(0.4)
                                                    )
                                                    .padding(.top, 4)
                                            }
                                            
                                            // Sphere positioned on active platform - moves with platform
                                            if step == gameService.currentStep {
                                                EmberSphere(
                                                    dangerLevel: gameService.dangerLevel,
                                                    isPulsing: gameService.dangerLevel > 0.5,
                                                    size: 60
                                                )
                                                .offset(y: -30) // 30px above platform top
                                                .transition(.scale.combined(with: .opacity))
                                            }
                                        }
                                        .frame(width: platformWidth, height: 100)
                                        .id(step)
                                    }
                                    
                                    // Add padding to center last platform
                                    Spacer()
                                        .frame(width: platformCenterX - platformWidth / 2)
                                }
                            }
                            .disabled(true)
                            .onChange(of: gameService.currentStep) { newStep in
                                withAnimation(.easeOut(duration: 0.3)) {
                                    proxy.scrollTo(newStep, anchor: .center)
                                }
                            }
                        }
                        
                        // Connection line and arrow - positioned as overlay
                        if gameService.isGameActive && !gameService.gameOver && gameService.currentStep < max(30, gameService.currentStep + 15) - 1 {
                            let nextStepHasHazard = gameService.hazards.contains { $0.position == gameService.currentStep + 1 }
                            
                            ScrollViewReader { _ in
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: platformSpacing) {
                                        Spacer()
                                            .frame(width: platformCenterX - platformWidth / 2)
                                        
                                        ForEach(0..<max(30, gameService.currentStep + 15), id: \.self) { step in
                                            if step == gameService.currentStep {
                                                HStack(spacing: 0) {
                                                    Spacer()
                                                        .frame(width: platformWidth / 2)
                                                    
                                                    // Line
                                                    Rectangle()
                                                        .fill(nextStepHasHazard ? Theme.secondaryAccent.opacity(0.6) : Theme.primaryAccent.opacity(0.4))
                                                        .frame(width: platformWidth + platformSpacing, height: 2)
                                                    
                                                    Spacer()
                                                }
                                                .offset(y: platformY - 25 - geometry.size.height / 2)
                                                
                                                // Arrow
                                                HStack {
                                                    Spacer()
                                                        .frame(width: platformWidth / 2 + (platformWidth + platformSpacing) / 2 - 6)
                                                    
                                                    Image(systemName: nextStepHasHazard ? "arrow.right.circle.fill" : "arrow.right")
                                                        .font(.system(size: nextStepHasHazard ? 16 : 12, weight: .bold))
                                                        .foregroundColor(nextStepHasHazard ? Theme.secondaryAccent : Theme.primaryAccent.opacity(0.6))
                                                    
                                                    Spacer()
                                                }
                                                .offset(y: platformY - 25 - geometry.size.height / 2)
                                            } else {
                                                Spacer()
                                                    .frame(width: platformWidth)
                                            }
                                        }
                                        
                                        Spacer()
                                            .frame(width: platformCenterX - platformWidth / 2)
                                    }
                                }
                                .disabled(true)
                                .allowsHitTesting(false)
                            }
                        }
                        
                        // Danger indicators for upcoming hazards
                        ScrollViewReader { _ in
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: platformSpacing) {
                                    Spacer()
                                        .frame(width: platformCenterX - platformWidth / 2)
                                    
                                    ForEach(0..<max(30, gameService.currentStep + 15), id: \.self) { step in
                                        if let hazard = gameService.hazards.first(where: { $0.position == step && $0.position > gameService.currentStep }) {
                                            let stepsAway = step - gameService.currentStep
                                            
                                            ZStack {
                                                Spacer()
                                                    .frame(width: platformWidth)
                                                
                                                VStack(spacing: 2) {
                                                    Image(systemName: "exclamationmark.triangle.fill")
                                                        .font(.system(size: 14))
                                                        .foregroundColor(Theme.secondaryAccent)
                                                    
                                                    Text("\(stepsAway)")
                                                        .font(.system(size: 10, weight: .bold))
                                                        .foregroundColor(Theme.secondaryAccent)
                                                        .padding(.horizontal, 4)
                                                        .padding(.vertical, 2)
                                                        .background(Theme.secondaryAccent.opacity(0.2))
                                                        .cornerRadius(4)
                                                }
                                                .offset(y: platformY - 75 - geometry.size.height / 2)
                                            }
                                        } else {
                                            Spacer()
                                                .frame(width: platformWidth)
                                        }
                                    }
                                    
                                    Spacer()
                                        .frame(width: platformCenterX - platformWidth / 2)
                                }
                            }
                            .disabled(true)
                            .allowsHitTesting(false)
                        }
                    }
                }
                
                // Controls
                VStack(spacing: 12) {
                    // Warning message if next step is hazard
                    if nextStepIsHazard {
                        HStack(spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(Theme.secondaryAccent)
                            Text("⚠️ Next step has a HAZARD! Use 'Secure Progress' to stop safely and save your rewards.")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundColor(Theme.secondaryAccent)
                                .multilineTextAlignment(.leading)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Theme.secondaryAccent.opacity(0.15))
                        .cornerRadius(10)
                        .padding(.horizontal, 24)
                    } else if let nextHazard = gameService.hazards.first(where: { $0.position > gameService.currentStep }) {
                        let stepsAway = nextHazard.position - gameService.currentStep
                        if stepsAway <= 3 {
                            HStack(spacing: 8) {
                                Image(systemName: "eye.fill")
                                    .foregroundColor(Theme.primaryAccent)
                                Text("Hazard approaching in \(stepsAway) step\(stepsAway == 1 ? "" : "s"). Consider securing your progress!")
                                    .font(.system(size: 12, weight: .regular))
                                    .foregroundColor(Theme.primaryAccent.opacity(0.9))
                                    .multilineTextAlignment(.leading)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Theme.primaryAccent.opacity(0.1))
                            .cornerRadius(8)
                            .padding(.horizontal, 24)
                        }
                    }
                    
                    CustomButton(
                        title: buttonTitle,
                        action: handleButtonAction,
                        isEnabled: buttonEnabled
                    )
                    .padding(.horizontal, 24)
                }
                .padding(.bottom, 30)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: {
                    if gameService.isGameActive {
                        gameService.secureProgress()
                    }
                    dismiss()
                }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(Theme.primaryAccent)
                }
            }
        }
        .onAppear {
            gameService.reset() // Clear any previous state
            gameService.startGame(difficulty: difficulty, level: level)
        }
        .overlay(
            // First-time hint overlay
            Group {
                if showHint && gameService.currentStep == 0 {
                    VStack {
                        Spacer()
                        
                        VStack(spacing: 12) {
                            Image(systemName: "lightbulb.fill")
                                .font(.system(size: 30))
                                .foregroundColor(Theme.primaryAccent)
                            
                            Text("How to Play")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(Theme.primaryAccent)
                            
                            VStack(alignment: .leading, spacing: 8) {
                                HStack(alignment: .top, spacing: 8) {
                                    Text("•")
                                        .foregroundColor(Theme.primaryAccent)
                                    Text("Tap 'Move Forward' to advance")
                                        .font(.system(size: 14))
                                        .foregroundColor(Theme.primaryAccent.opacity(0.9))
                                }
                                
                                HStack(alignment: .top, spacing: 8) {
                                    Text("•")
                                        .foregroundColor(Theme.secondaryAccent)
                                    Text("Red platforms are DANGEROUS - you cannot pass through them")
                                        .font(.system(size: 14))
                                        .foregroundColor(Theme.primaryAccent.opacity(0.9))
                                }
                                
                                HStack(alignment: .top, spacing: 8) {
                                    Text("•")
                                        .foregroundColor(Theme.primaryAccent)
                                    Text("Use 'Secure Progress' BEFORE hitting a hazard to save your rewards")
                                        .font(.system(size: 14))
                                        .foregroundColor(Theme.primaryAccent.opacity(0.9))
                                }
                            }
                            .padding(.horizontal, 20)
                            
                            Button(action: {
                                withAnimation {
                                    showHint = false
                                }
                            }) {
                                Text("Got it!")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(Theme.primaryBackground)
                                    .padding(.horizontal, 30)
                                    .padding(.vertical, 12)
                                    .background(Theme.accentGradient)
                                    .cornerRadius(10)
                            }
                            .padding(.top, 8)
                        }
                        .padding(24)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Theme.primaryBackground.opacity(0.95))
                                .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Theme.primaryAccent.opacity(0.3), lineWidth: 2)
                        )
                        .padding(.horizontal, 32)
                        .padding(.bottom, 100)
                    }
                    .background(Color.black.opacity(0.3))
                    .transition(.opacity.combined(with: .scale))
                }
            }
        )
        .onChange(of: gameService.gameOver) { newValue in
            if newValue && !wasSecured {
                // Game over due to hazard - no rewards
                finalDepth = gameService.currentStep
                wasSecured = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                    showRewards = true
                }
            }
        }
        .onChange(of: shouldDismiss) { newValue in
            if newValue {
                dismiss()
            }
        }
        .sheet(isPresented: $showRewards, onDismiss: {
            // After rewards are dismissed, go back to difficulty selection
            shouldDismiss = true
        }) {
            RewardsView(
                depth: finalDepth,
                difficulty: difficulty,
                level: level,
                wasSecured: wasSecured,
                onDismiss: {
                    showRewards = false
                }
            )
        }
    }
    
    private func hasHazard(at step: Int) -> Bool {
        gameService.hazards.contains { $0.position == step }
    }
    
    private func hazardType(at step: Int) -> HazardType? {
        gameService.hazards.first { $0.position == step }?.type
    }
    
    private var nextStepIsHazard: Bool {
        gameService.hazards.contains { $0.position == gameService.currentStep + 1 }
    }
    
    private var buttonTitle: String {
        if gameService.gameOver {
            return "View Results"
        } else if gameService.currentStep == 0 {
            return "Start Journey"
        } else {
            return "Move Forward"
        }
    }
    
    private var buttonEnabled: Bool {
        if gameService.gameOver {
            return true
        }
        return gameService.canMove && gameService.isGameActive && !gameService.gameOver
    }
    
    private func handleButtonAction() {
        if gameService.gameOver {
            // Game ended due to hazard - show results
            finalDepth = gameService.currentStep
            wasSecured = false
            showRewards = true
        } else {
            // Warn if next step is a hazard
            if nextStepIsHazard {
                // Strong haptic warning
                let notificationFeedback = UINotificationFeedbackGenerator()
                notificationFeedback.notificationOccurred(.warning)
            } else {
                // Normal haptic feedback
                let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
                impactFeedback.impactOccurred()
            }
            
            // Move forward - this will update currentStep
            gameService.moveForward()
            
            // Check if game ended after move (with slight delay to allow state update)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                if self.gameService.gameOver {
                    self.finalDepth = self.gameService.currentStep
                    self.wasSecured = false
                    // Small delay before showing results for visual feedback
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        self.showRewards = true
                    }
                }
            }
        }
    }
}

#Preview("iPhone SE") {
    NavigationView {
        GameView(difficulty: .calm, level: 1)
    }
    .previewDevice("iPhone SE (3rd generation)")
}

#Preview("iPhone 15 Pro Max") {
    NavigationView {
        GameView(difficulty: .calm, level: 1)
    }
    .previewDevice("iPhone 15 Pro Max")
}

#Preview("iPad Air 11\"") {
    NavigationView {
        GameView(difficulty: .calm, level: 1)
    }
    .previewDevice("iPad Air (11-inch) (M3)")
}
