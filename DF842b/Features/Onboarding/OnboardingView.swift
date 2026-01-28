//
//  OnboardingView.swift
//  DF842b
//
//  Created by IGOR on 27/01/2026.
//

import SwiftUI

struct OnboardingView: View {
    @StateObject private var persistence = PersistenceService.shared
    @State private var currentPage = 0
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Guide the Artifact",
            description: "Tap 'Move Forward' to advance step by step along the path.",
            showSphere: true
        ),
        OnboardingPage(
            title: "Watch for Hazards",
            description: "Red platforms mark dangers ahead. You cannot pass through them safely.",
            showSphere: true
        ),
        OnboardingPage(
            title: "Stop Before Hazards",
            description: "When you see a hazard on the next step, use 'Secure Progress' to stop safely and save your rewards.",
            showSphere: true
        ),
        OnboardingPage(
            title: "Begin Your Journey",
            description: "Move forward carefully, watch for red warnings, and secure your progress before hitting hazards.",
            showSphere: true
        )
    ]
    
    var body: some View {
        ZStack {
            Theme.backgroundGradient.ignoresSafeArea()
            
            TabView(selection: $currentPage) {
                ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                    OnboardingPageView(page: page)
                        .tag(index)
                }
            }
            .tabViewStyle(.page)
            .indexViewStyle(.page(backgroundDisplayMode: .always))
            
            VStack {
                Spacer()
                
                if currentPage == pages.count - 1 {
                    CustomButton(title: "Continue", action: {
                        persistence.completeOnboarding()
                    })
                    .padding(.horizontal, 32)
                    .padding(.bottom, 50)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let showSphere: Bool
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    @State private var sphereScale: CGFloat = 0.8
    @State private var sphereOpacity: Double = 0
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            if page.showSphere {
                EmberSphere(dangerLevel: 0.2, size: 100)
                    .scaleEffect(sphereScale)
                    .opacity(sphereOpacity)
                    .onAppear {
                        withAnimation(.easeOut(duration: 0.8)) {
                            sphereScale = 1.0
                            sphereOpacity = 1.0
                        }
                    }
            }
            
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(Theme.primaryAccent)
                    .multilineTextAlignment(.center)
                
                Text(page.description)
                    .font(.system(size: 18, weight: .regular))
                    .foregroundColor(Theme.primaryAccent.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .lineLimit(nil)
                    .padding(.horizontal, 40)
            }
            
            Spacer()
        }
        .padding()
    }
}

#Preview("iPhone SE") {
    OnboardingView()
        .previewDevice("iPhone SE (3rd generation)")
}

#Preview("iPhone 15 Pro Max") {
    OnboardingView()
        .previewDevice("iPhone 15 Pro Max")
}

#Preview("iPad Air 11\"") {
    OnboardingView()
        .previewDevice("iPad Air (11-inch) (M3)")
}
