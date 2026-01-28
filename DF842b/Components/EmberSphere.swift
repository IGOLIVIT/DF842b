//
//  EmberSphere.swift
//  DF842b
//
//  Created by IGOR on 27/01/2026.
//

import SwiftUI

struct EmberSphere: View {
    var dangerLevel: Double = 0.0
    var isPulsing: Bool = false
    var size: CGFloat = 60
    
    @State private var glowIntensity: Double = 0.5
    @State private var floatOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Outer glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Theme.primaryAccent.opacity(glowIntensity * 0.6),
                            Theme.primaryAccent.opacity(0)
                        ],
                        center: .center,
                        startRadius: size * 0.3,
                        endRadius: size * 0.8
                    )
                )
                .frame(width: size * 1.5, height: size * 1.5)
                .blur(radius: 8)
            
            // Main sphere
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Theme.primaryAccent.opacity(0.9),
                            Theme.secondaryAccent.opacity(0.7),
                            Theme.primaryAccent.opacity(0.5)
                        ],
                        center: UnitPoint(x: 0.3, y: 0.3),
                        startRadius: 0,
                        endRadius: size * 0.5
                    )
                )
                .frame(width: size, height: size)
                .overlay(
                    Circle()
                        .stroke(Theme.primaryAccent.opacity(0.3), lineWidth: 2)
                )
            
            // Inner core
            Circle()
                .fill(Theme.secondaryAccent.opacity(0.8))
                .frame(width: size * 0.3, height: size * 0.3)
                .blur(radius: 2)
        }
        .offset(y: floatOffset)
        .onAppear {
            startAnimations()
        }
        .onChange(of: dangerLevel) { newValue in
            updateDangerState(newValue)
        }
    }
    
    private func startAnimations() {
        // Floating animation
        withAnimation(
            Animation.easeInOut(duration: 2.0)
                .repeatForever(autoreverses: true)
        ) {
            floatOffset = -8
        }
        
        // Glow pulse
        withAnimation(
            Animation.easeInOut(duration: 1.5)
                .repeatForever(autoreverses: true)
        ) {
            glowIntensity = 0.8
        }
    }
    
    private func updateDangerState(_ level: Double) {
        if level > 0.5 {
            // Danger pulse
            withAnimation(
                Animation.easeInOut(duration: 0.3)
                    .repeatForever(autoreverses: true)
            ) {
                glowIntensity = min(1.0, 0.6 + level * 0.4)
            }
        }
    }
}

#Preview {
    ZStack {
        Theme.primaryBackground.ignoresSafeArea()
        EmberSphere(dangerLevel: 0.3)
    }
}
