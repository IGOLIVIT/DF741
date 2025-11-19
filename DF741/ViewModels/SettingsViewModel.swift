//
//  SettingsViewModel.swift
//  NeumaPuzzles
//
//  Created on 2025
//

import Foundation
import SwiftUI
import Combine

class SettingsViewModel: ObservableObject {
    @Published var difficultyPreference: DifficultyLevel {
        didSet {
            UserDefaults.standard.set(difficultyPreference.rawValue, forKey: "difficultyPreference")
        }
    }
    
    @Published var showConfirmation: Bool = false
    
    private var gameService: GameService
    
    init(gameService: GameService) {
        self.gameService = gameService
        
        // Load difficulty preference
        let difficultyString = UserDefaults.standard.string(forKey: "difficultyPreference") ?? "Easy"
        self.difficultyPreference = DifficultyLevel(rawValue: difficultyString) ?? .easy
    }
    
    func resetAllData() {
        // Reset statistics
        gameService.resetStatistics()
        
        // Reset settings to defaults
        difficultyPreference = .easy
        
        // Reset onboarding
        UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
        
        showConfirmation = false
    }
    
    func confirmReset() {
        showConfirmation = true
    }
}

