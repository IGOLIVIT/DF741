//
//  GameViewModel.swift
//  NeumaPuzzles
//
//  Created on 2025
//

import Foundation
import SwiftUI
import Combine

class GameViewModel: ObservableObject {
    @Published var currentPuzzleType: PuzzleType = .colorSequence
    @Published var difficulty: DifficultyLevel = .easy
    @Published var gameState: GameState = .ready
    @Published var score: Int = 0
    @Published var hintsUsed: Int = 0
    @Published var timeElapsed: TimeInterval = 0
    
    // Puzzle-specific published properties
    @Published var colorSequencePuzzle: ColorSequencePuzzle?
    @Published var patternMatchPuzzle: PatternMatchPuzzle?
    @Published var logicGridPuzzle: LogicGridPuzzle?
    @Published var shapeRotationPuzzle: ShapeRotationPuzzle?
    
    @Published var showingSequence: Bool = false
    @Published var currentSequenceIndex: Int = 0
    
    private var gameService: GameService
    private var gameSession: GameSession?
    private var timer: Timer?
    
    init(gameService: GameService) {
        self.gameService = gameService
    }
    
    // MARK: - Game Control
    func startNewGame(type: PuzzleType, difficulty: DifficultyLevel) {
        self.currentPuzzleType = type
        self.difficulty = difficulty
        self.gameState = .ready
        self.score = 0
        self.hintsUsed = 0
        self.timeElapsed = 0
        
        // Create new game session
        gameSession = GameSession(
            id: UUID(),
            puzzleType: type,
            difficulty: difficulty,
            startTime: Date(),
            endTime: nil,
            score: 0,
            hintsUsed: 0,
            completed: false
        )
        
        // Generate puzzle
        generatePuzzle()
        
        // Start game based on type
        if type == .colorSequence {
            startColorSequenceGame()
        } else {
            gameState = .playing
            startTimer()
        }
    }
    
    private func generatePuzzle() {
        switch currentPuzzleType {
        case .colorSequence:
            colorSequencePuzzle = gameService.generateColorSequencePuzzle(difficulty: difficulty)
        case .patternMatch:
            patternMatchPuzzle = gameService.generatePatternMatchPuzzle(difficulty: difficulty)
        case .logicGrid:
            logicGridPuzzle = gameService.generateLogicGridPuzzle(difficulty: difficulty)
        case .shapeRotation:
            shapeRotationPuzzle = gameService.generateShapeRotationPuzzle(difficulty: difficulty)
        }
    }
    
    func restartGame() {
        startNewGame(type: currentPuzzleType, difficulty: difficulty)
    }
    
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.timeElapsed += 0.1
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    // MARK: - Color Sequence Game
    private func startColorSequenceGame() {
        gameState = .showing
        showingSequence = true
        currentSequenceIndex = 0
        
        guard let puzzle = colorSequencePuzzle else { return }
        
        // Show sequence with delays
        showNextColorInSequence(puzzle: puzzle)
    }
    
    private func showNextColorInSequence(puzzle: ColorSequencePuzzle) {
        guard currentSequenceIndex < puzzle.sequence.count else {
            // Sequence shown, start playing
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.showingSequence = false
                self.gameState = .playing
                self.startTimer()
            }
            return
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.currentSequenceIndex += 1
            self.showNextColorInSequence(puzzle: puzzle)
        }
    }
    
    func selectColor(_ colorIndex: Int) {
        guard gameState == .playing, var puzzle = colorSequencePuzzle else { return }
        
        puzzle.userSequence.append(colorIndex)
        colorSequencePuzzle = puzzle
        
        // Check if sequence is complete
        if puzzle.isComplete {
            checkColorSequenceSolution()
        }
    }
    
    private func checkColorSequenceSolution() {
        guard let puzzle = colorSequencePuzzle else { return }
        
        stopTimer()
        
        if puzzle.isCorrect {
            completeGame(success: true)
        } else {
            gameState = .failed
            completeGame(success: false)
        }
    }
    
    // MARK: - Pattern Match Game
    func togglePatternCell(row: Int, col: Int) {
        guard gameState == .playing, var puzzle = patternMatchPuzzle else { return }
        
        let pos = puzzle.position(row: row, col: col)
        
        if puzzle.matchedPositions.contains(pos) {
            puzzle.matchedPositions.remove(pos)
        } else {
            if puzzle.patterns[row][col] == puzzle.targetPattern {
                puzzle.matchedPositions.insert(pos)
            }
        }
        
        patternMatchPuzzle = puzzle
        
        // Check if all matching patterns found
        checkPatternMatchCompletion()
    }
    
    private func checkPatternMatchCompletion() {
        guard let puzzle = patternMatchPuzzle else { return }
        
        // Count total target patterns
        var totalTargets = 0
        for row in 0..<puzzle.gridSize {
            for col in 0..<puzzle.gridSize {
                if puzzle.patterns[row][col] == puzzle.targetPattern {
                    totalTargets += 1
                }
            }
        }
        
        if puzzle.matchedPositions.count == totalTargets {
            stopTimer()
            completeGame(success: true)
        }
    }
    
    // MARK: - Logic Grid Game
    func updateLogicCell(row: Int, col: Int, value: Int?) {
        guard gameState == .playing, var puzzle = logicGridPuzzle else { return }
        
        // Check if cell is fixed
        if let hint = puzzle.hints.first(where: { $0.row == row && $0.col == col && $0.isFixed }) {
            return // Can't modify fixed cells
        }
        
        puzzle.grid[row][col] = value
        logicGridPuzzle = puzzle
        
        if puzzle.isComplete {
            checkLogicGridSolution()
        }
    }
    
    private func checkLogicGridSolution() {
        guard let puzzle = logicGridPuzzle else { return }
        
        stopTimer()
        
        if puzzle.isCorrect {
            completeGame(success: true)
        } else {
            gameState = .failed
            completeGame(success: false)
        }
    }
    
    // MARK: - Shape Rotation Game
    func rotateShape(at index: Int) {
        guard gameState == .playing, var puzzle = shapeRotationPuzzle else { return }
        
        puzzle.currentRotations[index] = (puzzle.currentRotations[index] + 90) % 360
        shapeRotationPuzzle = puzzle
        
        if puzzle.isCorrect {
            stopTimer()
            completeGame(success: true)
        }
    }
    
    // MARK: - Hints
    func useHint() {
        hintsUsed += 1
        
        switch currentPuzzleType {
        case .colorSequence:
            // Show first color of sequence briefly
            if let puzzle = colorSequencePuzzle, !puzzle.isComplete {
                let nextIndex = puzzle.userSequence.count
                if nextIndex < puzzle.sequence.count {
                    // Hint shown in UI by accessing puzzle.sequence
                }
            }
            
        case .patternMatch:
            // Highlight one correct unmatched cell
            if var puzzle = patternMatchPuzzle {
                for row in 0..<puzzle.gridSize {
                    for col in 0..<puzzle.gridSize {
                        let pos = puzzle.position(row: row, col: col)
                        if puzzle.patterns[row][col] == puzzle.targetPattern && !puzzle.matchedPositions.contains(pos) {
                            puzzle.matchedPositions.insert(pos)
                            patternMatchPuzzle = puzzle
                            return
                        }
                    }
                }
            }
            
        case .logicGrid:
            // Fill one correct empty cell
            if var puzzle = logicGridPuzzle {
                for row in 0..<puzzle.size {
                    for col in 0..<puzzle.size {
                        if puzzle.grid[row][col] == nil {
                            puzzle.grid[row][col] = puzzle.solution[row][col]
                            logicGridPuzzle = puzzle
                            return
                        }
                    }
                }
            }
            
        case .shapeRotation:
            // Rotate one shape to correct position
            if var puzzle = shapeRotationPuzzle {
                for i in 0..<puzzle.shapes.count {
                    if puzzle.currentRotations[i] != puzzle.targetRotations[i] {
                        puzzle.currentRotations[i] = puzzle.targetRotations[i]
                        shapeRotationPuzzle = puzzle
                        return
                    }
                }
            }
        }
    }
    
    // MARK: - Game Completion
    private func completeGame(success: Bool) {
        gameState = success ? .completed : .failed
        
        guard var session = gameSession else { return }
        
        session.endTime = Date()
        session.completed = success
        session.hintsUsed = hintsUsed
        
        if success {
            score = gameService.calculateScore(
                difficulty: difficulty,
                timeElapsed: timeElapsed,
                hintsUsed: hintsUsed,
                isCorrect: true
            )
            session.score = score
        }
        
        gameService.recordGameSession(session)
    }
    
    deinit {
        stopTimer()
    }
}

