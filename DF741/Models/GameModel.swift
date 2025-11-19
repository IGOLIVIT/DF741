//
//  GameModel.swift
//  NeumaPuzzles
//
//  Created on 2025
//

import Foundation
import SwiftUI

// MARK: - Game Types
enum PuzzleType: String, CaseIterable, Codable {
    case colorSequence = "Color Sequence"
    case patternMatch = "Pattern Match"
    case logicGrid = "Logic Grid"
    case shapeRotation = "Shape Rotation"
    
    var description: String {
        switch self {
        case .colorSequence:
            return "Remember and repeat the color sequence"
        case .patternMatch:
            return "Find matching patterns in the grid"
        case .logicGrid:
            return "Complete the logic puzzle"
        case .shapeRotation:
            return "Rotate shapes to match the target"
        }
    }
    
    var icon: String {
        switch self {
        case .colorSequence: return "square.grid.3x3.fill"
        case .patternMatch: return "square.grid.2x2.fill"
        case .logicGrid: return "square.grid.4x3.fill"
        case .shapeRotation: return "rotate.3d"
        }
    }
}

// MARK: - Difficulty Levels
enum DifficultyLevel: String, CaseIterable, Codable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    case expert = "Expert"
    
    var sequenceLength: Int {
        switch self {
        case .easy: return 4
        case .medium: return 6
        case .hard: return 8
        case .expert: return 10
        }
    }
    
    var gridSize: Int {
        switch self {
        case .easy: return 3
        case .medium: return 4
        case .hard: return 5
        case .expert: return 6
        }
    }
}

// MARK: - Game State
enum GameState: Equatable {
    case ready
    case playing
    case showing
    case waiting
    case completed
    case failed
}

// MARK: - Puzzle Data Models
struct ColorSequencePuzzle: Codable {
    let sequence: [Int] // Color indices
    var userSequence: [Int]
    let difficulty: DifficultyLevel
    
    var isComplete: Bool {
        return userSequence.count == sequence.count
    }
    
    var isCorrect: Bool {
        return userSequence == sequence
    }
}

struct PatternMatchPuzzle: Codable {
    let gridSize: Int
    let patterns: [[Int]] // 2D array of pattern IDs
    let targetPattern: Int
    var matchedPositions: Set<String>
    
    func position(row: Int, col: Int) -> String {
        return "\(row),\(col)"
    }
}

struct LogicGridPuzzle: Codable {
    let size: Int
    var grid: [[Int?]] // nil = empty, 0-3 = color/number
    let solution: [[Int]]
    let hints: [GridHint]
    
    var isComplete: Bool {
        for row in grid {
            for cell in row {
                if cell == nil {
                    return false
                }
            }
        }
        return true
    }
    
    var isCorrect: Bool {
        guard isComplete else { return false }
        for i in 0..<size {
            for j in 0..<size {
                if grid[i][j] != solution[i][j] {
                    return false
                }
            }
        }
        return true
    }
}

struct GridHint: Codable {
    let row: Int
    let col: Int
    let value: Int
    let isFixed: Bool
}

struct ShapeRotationPuzzle: Codable {
    let shapes: [RotatableShape]
    var currentRotations: [Int] // Degrees of rotation for each shape
    let targetRotations: [Int]
    
    var isCorrect: Bool {
        return currentRotations == targetRotations
    }
}

struct RotatableShape: Codable, Identifiable {
    let id: UUID
    let type: ShapeType
    let colorIndex: Int
    
    enum ShapeType: String, Codable {
        case triangle
        case square
        case pentagon
        case hexagon
    }
}

// MARK: - Game Session
struct GameSession: Codable {
    let id: UUID
    let puzzleType: PuzzleType
    let difficulty: DifficultyLevel
    let startTime: Date
    var endTime: Date?
    var score: Int
    var hintsUsed: Int
    var completed: Bool
    
    var duration: TimeInterval {
        return (endTime ?? Date()).timeIntervalSince(startTime)
    }
}

// MARK: - User Statistics
struct UserStatistics: Codable {
    var totalGamesPlayed: Int
    var totalGamesWon: Int
    var totalScore: Int
    var bestStreak: Int
    var currentStreak: Int
    var puzzleStats: [String: PuzzleStatistics] // PuzzleType.rawValue -> Stats
    
    var winRate: Double {
        guard totalGamesPlayed > 0 else { return 0 }
        return Double(totalGamesWon) / Double(totalGamesPlayed) * 100
    }
    
    static var empty: UserStatistics {
        return UserStatistics(
            totalGamesPlayed: 0,
            totalGamesWon: 0,
            totalScore: 0,
            bestStreak: 0,
            currentStreak: 0,
            puzzleStats: [:]
        )
    }
}

struct PuzzleStatistics: Codable {
    var played: Int
    var won: Int
    var bestTime: TimeInterval
    var averageScore: Double
    
    var winRate: Double {
        guard played > 0 else { return 0 }
        return Double(won) / Double(played) * 100
    }
}

// MARK: - Game Colors Helper
extension Color {
    // Puzzle colors
    static let puzzleColors: [Color] = [
        Color("ElementRed"),
        Color("ElementYellow"),
        Color.blue,
        Color.green,
        Color.purple,
        Color.orange
    ]
    
    static func puzzleColor(at index: Int) -> Color {
        return puzzleColors[index % puzzleColors.count]
    }
}

