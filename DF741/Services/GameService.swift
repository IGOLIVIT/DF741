//
//  GameService.swift
//  NeumaPuzzles
//
//  Created on 2025
//

import Foundation
import SwiftUI
import Combine

class GameService: ObservableObject {
    @Published var statistics: UserStatistics
    private let statisticsKey = "neumaUserStatistics"
    
    init() {
        // Load statistics from UserDefaults
        if let data = UserDefaults.standard.data(forKey: statisticsKey),
           let decoded = try? JSONDecoder().decode(UserStatistics.self, from: data) {
            self.statistics = decoded
        } else {
            self.statistics = .empty
        }
    }
    
    // MARK: - Statistics Management
    func saveStatistics() {
        if let encoded = try? JSONEncoder().encode(statistics) {
            UserDefaults.standard.set(encoded, forKey: statisticsKey)
        }
    }
    
    func recordGameSession(_ session: GameSession) {
        statistics.totalGamesPlayed += 1
        
        if session.completed {
            statistics.totalGamesWon += 1
            statistics.totalScore += session.score
            statistics.currentStreak += 1
            
            if statistics.currentStreak > statistics.bestStreak {
                statistics.bestStreak = statistics.currentStreak
            }
        } else {
            statistics.currentStreak = 0
        }
        
        // Update puzzle-specific stats
        let key = session.puzzleType.rawValue
        var puzzleStats = statistics.puzzleStats[key] ?? PuzzleStatistics(
            played: 0,
            won: 0,
            bestTime: .infinity,
            averageScore: 0
        )
        
        puzzleStats.played += 1
        if session.completed {
            puzzleStats.won += 1
            
            if session.duration < puzzleStats.bestTime {
                puzzleStats.bestTime = session.duration
            }
            
            let totalScore = puzzleStats.averageScore * Double(puzzleStats.won - 1) + Double(session.score)
            puzzleStats.averageScore = totalScore / Double(puzzleStats.won)
        }
        
        statistics.puzzleStats[key] = puzzleStats
        saveStatistics()
    }
    
    func resetStatistics() {
        statistics = .empty
        saveStatistics()
    }
    
    // MARK: - Puzzle Generation
    func generateColorSequencePuzzle(difficulty: DifficultyLevel) -> ColorSequencePuzzle {
        let length = difficulty.sequenceLength
        let sequence = (0..<length).map { _ in Int.random(in: 0..<6) }
        
        return ColorSequencePuzzle(
            sequence: sequence,
            userSequence: [],
            difficulty: difficulty
        )
    }
    
    func generatePatternMatchPuzzle(difficulty: DifficultyLevel) -> PatternMatchPuzzle {
        let size = difficulty.gridSize
        var patterns: [[Int]] = []
        
        // Generate random pattern grid
        for _ in 0..<size {
            var row: [Int] = []
            for _ in 0..<size {
                row.append(Int.random(in: 0..<4))
            }
            patterns.append(row)
        }
        
        // Pick a random pattern as target
        let targetPattern = Int.random(in: 0..<4)
        
        return PatternMatchPuzzle(
            gridSize: size,
            patterns: patterns,
            targetPattern: targetPattern,
            matchedPositions: Set<String>()
        )
    }
    
    func generateLogicGridPuzzle(difficulty: DifficultyLevel) -> LogicGridPuzzle {
        let size = difficulty.gridSize
        
        // Generate a valid Latin Square solution (unique values in each row and column)
        var solution: [[Int]] = []
        for i in 0..<size {
            var row: [Int] = []
            for j in 0..<size {
                // Latin square pattern: ensures uniqueness in rows and columns
                let value = (i + j) % size
                row.append(value)
            }
            solution.append(row)
        }
        
        // Shuffle the solution to make it random
        solution = shuffleLatinSquare(solution)
        
        // Create puzzle grid with some cells revealed
        var grid: [[Int?]] = Array(repeating: Array(repeating: nil, count: size), count: size)
        var hints: [GridHint] = []
        
        // Reveal cells based on difficulty (more reveals = easier)
        let revealCount = max(size + 2, size * size / (difficulty == .easy ? 2 : difficulty == .medium ? 3 : 4))
        var revealed = 0
        
        while revealed < revealCount {
            let row = Int.random(in: 0..<size)
            let col = Int.random(in: 0..<size)
            
            if grid[row][col] == nil {
                grid[row][col] = solution[row][col]
                hints.append(GridHint(row: row, col: col, value: solution[row][col], isFixed: true))
                revealed += 1
            }
        }
        
        return LogicGridPuzzle(
            size: size,
            grid: grid,
            solution: solution,
            hints: hints
        )
    }
    
    private func shuffleLatinSquare(_ grid: [[Int]]) -> [[Int]] {
        var result = grid
        let size = grid.count
        
        // Shuffle rows
        for i in (1..<size).reversed() {
            let j = Int.random(in: 0...i)
            if i != j {
                result.swapAt(i, j)
            }
        }
        
        // Shuffle columns
        for i in (1..<size).reversed() {
            let j = Int.random(in: 0...i)
            if i != j {
                for row in 0..<size {
                    let temp = result[row][i]
                    result[row][i] = result[row][j]
                    result[row][j] = temp
                }
            }
        }
        
        return result
    }
    
    func generateShapeRotationPuzzle(difficulty: DifficultyLevel) -> ShapeRotationPuzzle {
        let shapeCount = difficulty == .easy ? 3 : difficulty == .medium ? 4 : 5
        let shapeTypes: [RotatableShape.ShapeType] = [.triangle, .square, .pentagon, .hexagon]
        
        var shapes: [RotatableShape] = []
        var targetRotations: [Int] = []
        
        for _ in 0..<shapeCount {
            let shape = RotatableShape(
                id: UUID(),
                type: shapeTypes.randomElement()!,
                colorIndex: Int.random(in: 0..<6)
            )
            shapes.append(shape)
            
            // Target rotation in 90-degree increments
            let rotation = [0, 90, 180, 270].randomElement()!
            targetRotations.append(rotation)
        }
        
        // Start with random rotations
        let currentRotations = (0..<shapeCount).map { _ in [0, 90, 180, 270].randomElement()! }
        
        return ShapeRotationPuzzle(
            shapes: shapes,
            currentRotations: currentRotations,
            targetRotations: targetRotations
        )
    }
    
    // MARK: - Helper Methods
    private func shuffleGrid(_ grid: [[Int]]) -> [[Int]] {
        // Deprecated - use shuffleLatinSquare instead
        return grid
    }
    
    // MARK: - Score Calculation
    func calculateScore(
        difficulty: DifficultyLevel,
        timeElapsed: TimeInterval,
        hintsUsed: Int,
        isCorrect: Bool
    ) -> Int {
        guard isCorrect else { return 0 }
        
        let baseScore: Int
        switch difficulty {
        case .easy: baseScore = 100
        case .medium: baseScore = 200
        case .hard: baseScore = 300
        case .expert: baseScore = 500
        }
        
        // Time bonus (faster = more points)
        let timeTarget: TimeInterval = 60
        let timeBonus = max(0, Int((timeTarget - timeElapsed) * 2))
        
        // Hint penalty
        let hintPenalty = hintsUsed * 20
        
        return max(50, baseScore + timeBonus - hintPenalty)
    }
}

