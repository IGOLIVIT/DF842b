//
//  PlatformView.swift
//  DF842b
//
//  Created by IGOR on 27/01/2026.
//

import SwiftUI

struct PlatformView: View {
    let step: Int
    let isActive: Bool
    let hasHazard: Bool
    let hazardType: HazardType?
    let theme: LocationTheme
    
    var body: some View {
        ZStack {
            // Platform base
            RoundedRectangle(cornerRadius: 10)
                .fill(platformColor)
            
            // Hazard warning overlay
            if hasHazard {
                RoundedRectangle(cornerRadius: 10)
                    .fill(
                        LinearGradient(
                            colors: [
                                Theme.secondaryAccent.opacity(0.4),
                                Theme.secondaryAccent.opacity(0.2)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            // Active platform highlight
            if isActive {
                RoundedRectangle(cornerRadius: 10)
                    .fill(
                        LinearGradient(
                            colors: [
                                Theme.primaryAccent.opacity(0.3),
                                Theme.primaryAccent.opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            
            // Content
            Group {
                if hasHazard, let hazard = hazardType {
                    VStack(spacing: 4) {
                        hazardView(for: hazard)
                        Text("⚠️")
                            .font(.system(size: 16))
                    }
                } else if isActive {
                    // Show checkmark on active platform
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(Theme.primaryAccent)
                }
            }
        }
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(borderColor, lineWidth: isActive ? 3 : (hasHazard ? 2.5 : 1))
        )
        .shadow(
            color: isActive ? Theme.primaryAccent.opacity(0.4) : (hasHazard ? Theme.secondaryAccent.opacity(0.3) : Color.clear),
            radius: isActive ? 12 : (hasHazard ? 8 : 0),
            x: 0,
            y: isActive ? 4 : 2
        )
    }
    
    private var platformColor: Color {
        if hasHazard {
            return Theme.secondaryAccent.opacity(0.3)
        }
        return isActive ? Theme.primaryAccent.opacity(0.2) : Theme.primaryBackground.opacity(0.5)
    }
    
    private var borderColor: Color {
        if hasHazard {
            return Theme.secondaryAccent.opacity(0.8)
        }
        return isActive ? Theme.primaryAccent : Theme.primaryAccent.opacity(0.3)
    }
    
    @ViewBuilder
    private func hazardView(for hazard: HazardType) -> some View {
        switch hazard {
        case .crack:
            VStack(spacing: 2) {
                Path { path in
                    path.move(to: CGPoint(x: 15, y: 15))
                    path.addLine(to: CGPoint(x: 25, y: 10))
                    path.addLine(to: CGPoint(x: 35, y: 20))
                    path.addLine(to: CGPoint(x: 45, y: 12))
                    path.addLine(to: CGPoint(x: 55, y: 25))
                }
                .stroke(Theme.secondaryAccent, lineWidth: 3)
                
                Path { path in
                    path.move(to: CGPoint(x: 20, y: 30))
                    path.addLine(to: CGPoint(x: 30, y: 25))
                    path.addLine(to: CGPoint(x: 40, y: 35))
                }
                .stroke(Theme.secondaryAccent.opacity(0.7), lineWidth: 2)
            }
            
        case .heatWave:
            HStack(spacing: 3) {
                ForEach(0..<6) { index in
                    Circle()
                        .fill(Theme.secondaryAccent.opacity(0.8))
                        .frame(width: 7, height: 7)
                        .offset(y: sin(Double(index) * 0.8) * 3)
                }
            }
            
        case .collapsingTile:
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Theme.secondaryAccent.opacity(0.6))
                    .frame(width: 35, height: 35)
                
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(Theme.secondaryAccent)
            }
        }
    }
}

#Preview {
    VStack(spacing: 10) {
        PlatformView(step: 0, isActive: true, hasHazard: false, hazardType: nil, theme: .charredPassages)
        PlatformView(step: 1, isActive: false, hasHazard: true, hazardType: .crack, theme: .charredPassages)
        PlatformView(step: 2, isActive: false, hasHazard: true, hazardType: .heatWave, theme: .charredPassages)
    }
    .padding()
    .background(Theme.primaryBackground)
}
