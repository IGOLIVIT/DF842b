//
//  CustomButton.swift
//  DF842b
//
//  Created by IGOR on 27/01/2026.
//

import SwiftUI

struct CustomButton: View {
    let title: String
    let action: () -> Void
    var style: ButtonStyle = .primary
    var isEnabled: Bool = true
    
    enum ButtonStyle {
        case primary
        case secondary
        case danger
    }
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(foregroundColor)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(backgroundColor)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(borderColor, lineWidth: 2)
                )
                .cornerRadius(12)
                .shadow(color: shadowColor, radius: isPressed ? 2 : 8, x: 0, y: isPressed ? 0 : 4)
                .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1.0 : 0.5)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if isEnabled {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
    }
    
    private var foregroundColor: Color {
        switch style {
        case .primary, .danger:
            return Theme.primaryBackground
        case .secondary:
            return Theme.primaryAccent
        }
    }
    
    private var backgroundColor: some View {
        switch style {
        case .primary:
            return AnyView(Theme.accentGradient)
        case .secondary:
            return AnyView(Color.clear)
        case .danger:
            return AnyView(
                LinearGradient(
                    colors: [Theme.secondaryAccent, Theme.secondaryAccent.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
        }
    }
    
    private var borderColor: Color {
        switch style {
        case .primary:
            return Theme.primaryAccent.opacity(0.5)
        case .secondary:
            return Theme.primaryAccent
        case .danger:
            return Theme.secondaryAccent.opacity(0.5)
        }
    }
    
    private var shadowColor: Color {
        switch style {
        case .primary:
            return Theme.primaryAccent.opacity(0.4)
        case .secondary:
            return Theme.primaryAccent.opacity(0.2)
        case .danger:
            return Theme.secondaryAccent.opacity(0.4)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        CustomButton(title: "Primary Button", action: {})
        CustomButton(title: "Secondary Button", action: {}, style: .secondary)
        CustomButton(title: "Danger Button", action: {}, style: .danger)
    }
    .padding()
    .background(Theme.primaryBackground)
}
