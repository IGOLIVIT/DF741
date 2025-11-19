//
//  NeumaPuzzlesApp.swift
//  NeumaPuzzles
//
//  Created on 2025
//

import SwiftUI

@main
struct NeumaPuzzlesApp: App {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                ContentView()
            } else {
                OnboardingView()
            }
        }
    }
}
