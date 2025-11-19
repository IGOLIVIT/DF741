//
//  OnboardingView.swift
//  NeumaPuzzles
//
//  Created on 2025
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0
    @State private var animateElements = false
    
    private let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Puzzle Games",
            description: "Challenge your mind with 4 unique puzzle types designed to test your logic and pattern recognition skills.",
            icon: "brain.head.profile",
            color: Color("ElementRed")
        ),
        OnboardingPage(
            title: "Track Progress",
            description: "Monitor your statistics, win rate, and streak as you improve your skills.",
            icon: "chart.bar.fill",
            color: Color("ElementYellow")
        ),
        OnboardingPage(
            title: "Ready?",
            description: "Choose your difficulty and start playing!",
            icon: "play.circle.fill",
            color: Color("ElementRed")
        )
    ]
    
    var body: some View {
        ZStack {
            AnimatedGradientBackground()
            
            VStack(spacing: 0) {
                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index], animateElements: $animateElements)
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                // Page indicator
                HStack(spacing: 12) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? Color("ElementYellow") : Color.white.opacity(0.3))
                            .frame(width: currentPage == index ? 12 : 8, height: currentPage == index ? 12 : 8)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }
                .padding(.bottom, 30)
                
                // Navigation buttons
                HStack(spacing: 20) {
                    if currentPage > 0 {
                        Button(action: {
                            withAnimation {
                                currentPage -= 1
                            }
                        }) {
                            HStack {
                                Image(systemName: "chevron.left")
                                Text("Back")
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 120, height: 50)
                        }
                        .buttonStyle(NeumorphicButtonStyle(color: Color("ElementRed").opacity(0.7)))
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        if currentPage < pages.count - 1 {
                            withAnimation {
                                currentPage += 1
                            }
                        } else {
                            completeOnboarding()
                        }
                    }) {
                        HStack {
                            Text(currentPage < pages.count - 1 ? "Next" : "Get Started")
                            if currentPage == pages.count - 1 {
                                Image(systemName: "arrow.right")
                            } else {
                                Image(systemName: "chevron.right")
                            }
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(width: currentPage == pages.count - 1 ? 160 : 120, height: 50)
                    }
                    .buttonStyle(NeumorphicButtonStyle(color: Color("ElementRed")))
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            animateElements = true
        }
        .onChange(of: currentPage) { _ in
            animateElements = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                animateElements = true
            }
        }
    }
    
    private func completeOnboarding() {
        withAnimation {
            hasCompletedOnboarding = true
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let icon: String
    let color: Color
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    @Binding var animateElements: Bool
    
    var body: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Icon with animation
            ZStack {
                Circle()
                    .fill(page.color.opacity(0.2))
                    .frame(width: 180, height: 180)
                    .blur(radius: 20)
                
                Image(systemName: page.icon)
                    .font(.system(size: 80, weight: .bold))
                    .foregroundColor(page.color)
                    .shadow(color: page.color.opacity(0.5), radius: 20)
            }
            .scaleEffect(animateElements ? 1.0 : 0.5)
            .opacity(animateElements ? 1.0 : 0.0)
            .animation(.spring(response: 0.6, dampingFraction: 0.7), value: animateElements)
            
            Spacer()
                .frame(height: 50)
            
            // Title
            Text(page.title)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
                .offset(y: animateElements ? 0 : 50)
                .opacity(animateElements ? 1.0 : 0.0)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.2), value: animateElements)
            
            // Description
            Text(page.description)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
                .lineSpacing(8)
                .offset(y: animateElements ? 0 : 50)
                .opacity(animateElements ? 1.0 : 0.0)
                .animation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.3), value: animateElements)
            
            Spacer()
        }
    }
}

struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView()
    }
}

