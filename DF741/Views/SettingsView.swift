//
//  SettingsView.swift
//  NeumaPuzzles
//
//  Created on 2025
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: SettingsViewModel
    @ObservedObject var gameService: GameService
    
    init(gameService: GameService) {
        self.gameService = gameService
        _viewModel = StateObject(wrappedValue: SettingsViewModel(gameService: gameService))
    }
    
    var body: some View {
        ZStack {
            AnimatedGradientBackground()
            
            ScrollView {
                VStack(spacing: 30) {
                    // Header
                    HStack {
                        Button(action: {
                            dismiss()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.white.opacity(0.8))
                        }
                        
                        Spacer()
                        
                        Text("Settings")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        // Placeholder for symmetry
                        Color.clear
                            .frame(width: 30, height: 30)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // Statistics Card
                    NeumorphicCard(color: Color("BackgroundRed")) {
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Your Statistics")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(Color("ElementYellow"))
                            
                            VStack(spacing: 15) {
                                StatRow(label: "Games Played", value: "\(gameService.statistics.totalGamesPlayed)")
                                StatRow(label: "Games Won", value: "\(gameService.statistics.totalGamesWon)")
                                StatRow(label: "Win Rate", value: String(format: "%.1f%%", gameService.statistics.winRate))
                                StatRow(label: "Total Score", value: "\(gameService.statistics.totalScore)")
                                StatRow(label: "Best Streak", value: "\(gameService.statistics.bestStreak)")
                                StatRow(label: "Current Streak", value: "\(gameService.statistics.currentStreak)")
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Game Settings
                    NeumorphicCard(color: Color("BackgroundRed")) {
                        VStack(alignment: .leading, spacing: 20) {
                            Text("Game Settings")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(Color("ElementYellow"))
                            
                            // Difficulty Preference
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Default Difficulty")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(.white)
                                
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(DifficultyLevel.allCases, id: \.self) { difficulty in
                                            Button(action: {
                                                viewModel.difficultyPreference = difficulty
                                            }) {
                                                VStack(spacing: 6) {
                                                    Text(difficulty.rawValue)
                                                        .font(.system(size: 16, weight: .bold))
                                                        .foregroundColor(.white)
                                                    Text("Grid: \(difficulty.gridSize)x\(difficulty.gridSize)")
                                                        .font(.system(size: 11, weight: .medium))
                                                        .foregroundColor(.white.opacity(0.7))
                                                }
                                                .padding(.horizontal, 20)
                                                .padding(.vertical, 12)
                                                .background(
                                                    RoundedRectangle(cornerRadius: 12)
                                                        .fill(viewModel.difficultyPreference == difficulty ? Color("ElementYellow") : Color("BackgroundDark"))
                                                        .shadow(color: .black.opacity(0.5), radius: 4, x: 2, y: 2)
                                                )
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Puzzle-Specific Statistics
                    if !gameService.statistics.puzzleStats.isEmpty {
                        NeumorphicCard(color: Color("BackgroundRed")) {
                            VStack(alignment: .leading, spacing: 20) {
                                Text("Puzzle Statistics")
                                    .font(.system(size: 24, weight: .bold))
                                    .foregroundColor(Color("ElementYellow"))
                                
                                ForEach(Array(gameService.statistics.puzzleStats.keys.sorted()), id: \.self) { key in
                                    if let stats = gameService.statistics.puzzleStats[key] {
                                        PuzzleStatCard(puzzleName: key, stats: stats)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Danger Zone
                    NeumorphicCard(color: Color("BackgroundRed").opacity(0.8)) {
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Danger Zone")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.red)
                            
                            Text("This will reset all your progress, statistics, and settings. This action cannot be undone.")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                                .lineSpacing(4)
                            
                            Button(action: {
                                viewModel.confirmReset()
                            }) {
                                Text("Reset All Data")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                            }
                            .buttonStyle(NeumorphicButtonStyle(color: .red.opacity(0.8)))
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)
                }
            }
        }
        .alert("Reset All Data?", isPresented: $viewModel.showConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                viewModel.resetAllData()
                dismiss()
            }
        } message: {
            Text("This will delete all your progress, statistics, and settings. This action cannot be undone.")
        }
    }
}

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
            
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color("ElementYellow"))
        }
    }
}

struct PuzzleStatCard: View {
    let puzzleName: String
    let stats: PuzzleStatistics
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(puzzleName)
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Played")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    Text("\(stats.played)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color("ElementYellow"))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Won")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    Text("\(stats.won)")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color("ElementYellow"))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Win Rate")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                    Text(String(format: "%.0f%%", stats.winRate))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color("ElementYellow"))
                }
                
                if stats.bestTime != .infinity {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Best Time")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundColor(.white.opacity(0.6))
                        Text(String(format: "%.1fs", stats.bestTime))
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(Color("ElementYellow"))
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color("BackgroundDark").opacity(0.5))
        )
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView(gameService: GameService())
    }
}

