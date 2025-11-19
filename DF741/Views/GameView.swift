//
//  GameView.swift
//  NeumaPuzzles
//
//  Created on 2025
//

import SwiftUI

struct GameView: View {
    @StateObject private var viewModel: GameViewModel
    @ObservedObject var gameService: GameService
    @Environment(\.dismiss) private var dismiss
    
    let puzzleType: PuzzleType
    let difficulty: DifficultyLevel
    
    init(puzzleType: PuzzleType, difficulty: DifficultyLevel, gameService: GameService) {
        self.puzzleType = puzzleType
        self.difficulty = difficulty
        self.gameService = gameService
        _viewModel = StateObject(wrappedValue: GameViewModel(gameService: gameService))
    }
    
    var body: some View {
        ZStack {
            AnimatedGradientBackground()
            
            VStack(spacing: 20) {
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
                    
                    VStack(spacing: 4) {
                        Text(puzzleType.rawValue)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text(difficulty.rawValue)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(Color("ElementYellow"))
                    }
                    
                    Spacer()
                    
                    // Timer
                    Text(String(format: "%.1f", viewModel.timeElapsed))
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color("ElementYellow"))
                        .frame(width: 60)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                // Game content based on puzzle type
                Group {
                    switch puzzleType {
                    case .colorSequence:
                        ColorSequenceGameView(viewModel: viewModel)
                    case .patternMatch:
                        PatternMatchGameView(viewModel: viewModel)
                    case .logicGrid:
                        LogicGridGameView(viewModel: viewModel)
                    case .shapeRotation:
                        ShapeRotationGameView(viewModel: viewModel)
                    }
                }
                
                // Hint button
                if viewModel.gameState == .playing {
                    Button(action: {
                        viewModel.useHint()
                    }) {
                        HStack {
                            Image(systemName: "lightbulb.fill")
                            Text("Hint")
                            Text("(\(viewModel.hintsUsed))")
                                .font(.system(size: 12))
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(NeumorphicButtonStyle(color: Color("ElementYellow").opacity(0.8)))
                }
                
                Spacer()
            }
            
            // Game over overlay
            if viewModel.gameState == .completed || viewModel.gameState == .failed {
                GameOverOverlay(
                    success: viewModel.gameState == .completed,
                    score: viewModel.score,
                    timeElapsed: viewModel.timeElapsed,
                    hintsUsed: viewModel.hintsUsed,
                    onRestart: {
                        viewModel.restartGame()
                    },
                    onExit: {
                        dismiss()
                    }
                )
            }
        }
        .onAppear {
            viewModel.startNewGame(type: puzzleType, difficulty: difficulty)
        }
    }
}

// MARK: - Color Sequence Game View
struct ColorSequenceGameView: View {
    @ObservedObject var viewModel: GameViewModel
    
    var body: some View {
        VStack(spacing: 30) {
            // Instructions
            Text(viewModel.showingSequence ? "Watch the sequence..." : "Repeat the sequence")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
                .padding()
            
            // Color grid
            if let puzzle = viewModel.colorSequencePuzzle {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 15), count: 3), spacing: 15) {
                    ForEach(0..<6, id: \.self) { index in
                        Button(action: {
                            if !viewModel.showingSequence {
                                viewModel.selectColor(index)
                            }
                        }) {
                            NeumorphicGridCell(
                                color: Color.puzzleColor(at: index),
                                isSelected: isColorHighlighted(index: index, puzzle: puzzle),
                                size: 80
                            )
                        }
                        .disabled(viewModel.showingSequence)
                    }
                }
                .padding(.horizontal, 30)
                
                // Progress
                if !viewModel.showingSequence {
                    HStack(spacing: 8) {
                        ForEach(0..<puzzle.sequence.count, id: \.self) { index in
                            Circle()
                                .fill(index < puzzle.userSequence.count ? Color("ElementYellow") : Color.white.opacity(0.3))
                                .frame(width: 10, height: 10)
                        }
                    }
                    .padding(.top, 10)
                }
            } else {
                // Loading state
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
                Text("Loading puzzle...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }
    
    private func isColorHighlighted(index: Int, puzzle: ColorSequencePuzzle) -> Bool {
        if viewModel.showingSequence {
            let currentIndex = viewModel.currentSequenceIndex - 1
            return currentIndex >= 0 && currentIndex < puzzle.sequence.count && puzzle.sequence[currentIndex] == index
        }
        return false
    }
}

// MARK: - Pattern Match Game View
struct PatternMatchGameView: View {
    @ObservedObject var viewModel: GameViewModel
    
    var body: some View {
        VStack(spacing: 30) {
            if let puzzle = viewModel.patternMatchPuzzle {
                // Target pattern
                Text("Find all:")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                NeumorphicGridCell(
                    color: Color.puzzleColor(at: puzzle.targetPattern),
                    size: 60
                )
                
                // Grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: puzzle.gridSize), spacing: 12) {
                    ForEach(0..<puzzle.gridSize, id: \.self) { row in
                        ForEach(0..<puzzle.gridSize, id: \.self) { col in
                            Button(action: {
                                viewModel.togglePatternCell(row: row, col: col)
                            }) {
                                let pos = puzzle.position(row: row, col: col)
                                NeumorphicGridCell(
                                    color: Color.puzzleColor(at: puzzle.patterns[row][col]),
                                    isSelected: puzzle.matchedPositions.contains(pos),
                                    size: cellSize(for: puzzle.gridSize)
                                )
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
            } else {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
                Text("Loading puzzle...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }
    
    private func cellSize(for gridSize: Int) -> CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let totalPadding: CGFloat = 40 + CGFloat(gridSize - 1) * 12
        return (screenWidth - totalPadding) / CGFloat(gridSize)
    }
}

// MARK: - Logic Grid Game View
struct LogicGridGameView: View {
    @ObservedObject var viewModel: GameViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            if let puzzle = viewModel.logicGridPuzzle {
                VStack(spacing: 8) {
                    Text("Latin Square Puzzle")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color("ElementYellow"))
                    Text("Each row & column must have unique colors")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    Text("Tap cells to cycle through colors")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundColor(.white.opacity(0.6))
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
                .padding(.bottom, 10)
                
                // Grid
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: puzzle.size), spacing: 8) {
                    ForEach(0..<puzzle.size, id: \.self) { row in
                        ForEach(0..<puzzle.size, id: \.self) { col in
                            LogicGridCell(
                                value: puzzle.grid[row][col],
                                isFixed: puzzle.hints.contains(where: { $0.row == row && $0.col == col && $0.isFixed }),
                                size: cellSize(for: puzzle.size)
                            ) {
                                cycleValue(row: row, col: col, puzzle: puzzle)
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                
                // Color legend
                HStack(spacing: 12) {
                    ForEach(0..<puzzle.size, id: \.self) { index in
                        VStack(spacing: 4) {
                            Circle()
                                .fill(Color.puzzleColor(at: index))
                                .frame(width: 30, height: 30)
                            Text("\(index)")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                }
                .padding(.top, 10)
            } else {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
                Text("Loading puzzle...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }
    
    private func cellSize(for gridSize: Int) -> CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let totalPadding: CGFloat = 40 + CGFloat(gridSize - 1) * 8
        return (screenWidth - totalPadding) / CGFloat(gridSize)
    }
    
    private func cycleValue(row: Int, col: Int, puzzle: LogicGridPuzzle) {
        if let current = puzzle.grid[row][col] {
            let next = (current + 1) % puzzle.size
            viewModel.updateLogicCell(row: row, col: col, value: next)
        } else {
            viewModel.updateLogicCell(row: row, col: col, value: 0)
        }
    }
}

struct LogicGridCell: View {
    let value: Int?
    let isFixed: Bool
    let size: CGFloat
    let onTap: () -> Void
    
    var body: some View {
        Button(action: {
            if !isFixed {
                onTap()
            }
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(value != nil ? Color.puzzleColor(at: value!) : Color("BackgroundDark"))
                    .frame(width: size, height: size)
                    .shadow(color: .black.opacity(0.5), radius: 4, x: 2, y: 2)
                
                if isFixed {
                    Image(systemName: "lock.fill")
                        .font(.system(size: size * 0.3))
                        .foregroundColor(.white.opacity(0.5))
                }
                
                if let value = value, !isFixed {
                    Text("\(value)")
                        .font(.system(size: size * 0.4, weight: .bold))
                        .foregroundColor(.white)
                }
            }
        }
        .disabled(isFixed)
    }
}

// MARK: - Shape Rotation Game View
struct ShapeRotationGameView: View {
    @ObservedObject var viewModel: GameViewModel
    
    var body: some View {
        VStack(spacing: 40) {
            if let puzzle = viewModel.shapeRotationPuzzle {
                Text("Rotate shapes to match targets")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                
                // Target shapes
                VStack(spacing: 15) {
                    Text("Target")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(Color("ElementYellow"))
                    
                    HStack(spacing: 20) {
                        ForEach(Array(puzzle.shapes.enumerated()), id: \.element.id) { index, shape in
                            ShapeView(
                                shape: shape,
                                rotation: Double(puzzle.targetRotations[index]),
                                size: 50
                            )
                        }
                    }
                }
                
                Divider()
                    .background(Color.white.opacity(0.3))
                    .padding(.horizontal, 30)
                
                // Current shapes (tappable)
                VStack(spacing: 15) {
                    Text("Your Shapes (Tap to Rotate)")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                    
                    HStack(spacing: 20) {
                        ForEach(Array(puzzle.shapes.enumerated()), id: \.element.id) { index, shape in
                            Button(action: {
                                viewModel.rotateShape(at: index)
                            }) {
                                ShapeView(
                                    shape: shape,
                                    rotation: Double(puzzle.currentRotations[index]),
                                    size: 60
                                )
                            }
                        }
                    }
                }
            } else {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(1.5)
                Text("Loading puzzle...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }
}

struct ShapeView: View {
    let shape: RotatableShape
    let rotation: Double
    let size: CGFloat
    
    var body: some View {
        ZStack {
            // Shape with rotation
            Group {
                switch shape.type {
                case .triangle:
                    Triangle()
                        .fill(Color.puzzleColor(at: shape.colorIndex))
                case .square:
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.puzzleColor(at: shape.colorIndex))
                case .pentagon:
                    Pentagon()
                        .fill(Color.puzzleColor(at: shape.colorIndex))
                case .hexagon:
                    Hexagon()
                        .fill(Color.puzzleColor(at: shape.colorIndex))
                }
            }
            .frame(width: size, height: size)
            .overlay(
                // Orientation marker (dot at top)
                Circle()
                    .fill(Color.white)
                    .frame(width: size * 0.15, height: size * 0.15)
                    .offset(y: -size * 0.35)
            )
            .rotationEffect(.degrees(rotation))
            .shadow(color: .black.opacity(0.5), radius: 4, x: 2, y: 2)
        }
        .frame(width: size + 10, height: size + 10)
    }
}

// MARK: - Shape Polygons
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

struct Pentagon: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        for i in 0..<5 {
            let angle = Double(i) * 2 * .pi / 5 - .pi / 2
            let point = CGPoint(
                x: center.x + radius * CGFloat(cos(angle)),
                y: center.y + radius * CGFloat(sin(angle))
            )
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

struct Hexagon: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        for i in 0..<6 {
            let angle = Double(i) * 2 * .pi / 6
            let point = CGPoint(
                x: center.x + radius * CGFloat(cos(angle)),
                y: center.y + radius * CGFloat(sin(angle))
            )
            if i == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}

// MARK: - Game Over Overlay
struct GameOverOverlay: View {
    let success: Bool
    let score: Int
    let timeElapsed: TimeInterval
    let hintsUsed: Int
    let onRestart: () -> Void
    let onExit: () -> Void
    
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()
            
            NeumorphicCard(color: Color("BackgroundRed")) {
                VStack(spacing: 25) {
                    // Icon
                    Image(systemName: success ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(success ? Color("ElementYellow") : .red)
                    
                    // Title
                    Text(success ? "Puzzle Completed!" : "Try Again")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    
                    if success {
                        // Stats
                        VStack(spacing: 15) {
                            StatRow(label: "Score", value: "\(score)")
                            StatRow(label: "Time", value: String(format: "%.1fs", timeElapsed))
                            StatRow(label: "Hints Used", value: "\(hintsUsed)")
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color("BackgroundDark").opacity(0.5))
                        )
                    }
                    
                    // Buttons
                    HStack(spacing: 20) {
                        Button(action: onExit) {
                            HStack {
                                Image(systemName: "house.fill")
                                Text("Menu")
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 120, height: 50)
                        }
                        .buttonStyle(NeumorphicButtonStyle(color: Color("ElementRed").opacity(0.7)))
                        
                        Button(action: onRestart) {
                            HStack {
                                Image(systemName: "arrow.clockwise")
                                Text("Retry")
                            }
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 120, height: 50)
                        }
                        .buttonStyle(NeumorphicButtonStyle(color: Color("ElementYellow")))
                    }
                }
            }
            .padding(30)
            .scaleEffect(scale)
            .opacity(opacity)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                scale = 1.0
                opacity = 1.0
            }
        }
    }
}

struct GameView_Previews: PreviewProvider {
    static var previews: some View {
        GameView(puzzleType: .colorSequence, difficulty: .easy, gameService: GameService())
    }
}

