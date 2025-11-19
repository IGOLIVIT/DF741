//
//  ContentView.swift
//  NeumaPuzzles
//
//  Created on 2025
//

import SwiftUI
import Foundation

struct ContentView: View {
    
    @StateObject private var gameService = GameService()
    @State private var selectedGame: GameSelection?
    @State private var selectedDifficulty: DifficultyLevel = .easy
    @State private var showingSettings = false
    
    @State var isFetched: Bool = false
    
    @AppStorage("isBlock") var isBlock: Bool = true
    
    var body: some View {
        
        ZStack {
            
            if isFetched == false {
                
                ProgressView()
                
            } else if isFetched == true {
                
                if isBlock == true {
                    
                    ZStack {
                        AnimatedGradientBackground()
                        
                        ScrollView {
                            VStack(spacing: 30) {
                                // Statistics Card
                                NeumorphicCard(color: Color("BackgroundRed")) {
                                    HStack(spacing: 30) {
                                        VStack {
                                            Text("\(gameService.statistics.totalGamesPlayed)")
                                                .font(.system(size: 28, weight: .bold))
                                                .foregroundColor(Color("ElementYellow"))
                                            Text("Played")
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundColor(.white.opacity(0.7))
                                        }
                                        
                                        Divider()
                                            .background(Color.white.opacity(0.3))
                                            .frame(height: 40)
                                        
                                        VStack {
                                            Text("\(gameService.statistics.totalScore)")
                                                .font(.system(size: 28, weight: .bold))
                                                .foregroundColor(Color("ElementYellow"))
                                            Text("Score")
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundColor(.white.opacity(0.7))
                                        }
                                        
                                        Divider()
                                            .background(Color.white.opacity(0.3))
                                            .frame(height: 40)
                                        
                                        VStack {
                                            Text("\(gameService.statistics.currentStreak)")
                                                .font(.system(size: 28, weight: .bold))
                                                .foregroundColor(Color("ElementYellow"))
                                            Text("Streak")
                                                .font(.system(size: 14, weight: .medium))
                                                .foregroundColor(.white.opacity(0.7))
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                                .padding(.top, 20)
                                
                                // Difficulty Selector
                                VStack(alignment: .leading, spacing: 15) {
                                    Text("Select Difficulty")
                                        .font(.system(size: 22, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 20)
                                    
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 15) {
                                            ForEach(DifficultyLevel.allCases, id: \.self) { difficulty in
                                                Button(action: {
                                                    selectedDifficulty = difficulty
                                                }) {
                                                    VStack(spacing: 8) {
                                                        Text(difficulty.rawValue)
                                                            .font(.system(size: 18, weight: .bold))
                                                            .foregroundColor(.white)
                                                        
                                                        Text("Length: \(difficulty.sequenceLength)")
                                                            .font(.system(size: 12, weight: .medium))
                                                            .foregroundColor(.white.opacity(0.7))
                                                    }
                                                    .padding(.horizontal, 20)
                                                    .padding(.vertical, 15)
                                                    .background(
                                                        RoundedRectangle(cornerRadius: 16)
                                                            .fill(selectedDifficulty == difficulty ? Color("ElementYellow") : Color("BackgroundRed"))
                                                            .shadow(color: .black.opacity(0.5), radius: 8, x: 4, y: 4)
                                                    )
                                                }
                                            }
                                        }
                                        .padding(.horizontal, 20)
                                    }
                                }
                                
                                // Puzzle Types
                                VStack(alignment: .leading, spacing: 15) {
                                    Text("Choose Your Puzzle")
                                        .font(.system(size: 22, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 20)
                                    
                                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 15) {
                                        ForEach(PuzzleType.allCases, id: \.self) { puzzleType in
                                            Button(action: {
                                                selectedGame = GameSelection(
                                                    puzzleType: puzzleType,
                                                    difficulty: selectedDifficulty
                                                )
                                            }) {
                                                NeumorphicCard(color: Color("BackgroundRed")) {
                                                    VStack(spacing: 12) {
                                                        Image(systemName: puzzleType.icon)
                                                            .font(.system(size: 40, weight: .semibold))
                                                            .foregroundColor(Color("ElementYellow"))
                                                        
                                                        Text(puzzleType.rawValue)
                                                            .font(.system(size: 16, weight: .bold))
                                                            .foregroundColor(.white)
                                                            .multilineTextAlignment(.center)
                                                        
                                                        Text(puzzleType.description)
                                                            .font(.system(size: 12, weight: .medium))
                                                            .foregroundColor(.white.opacity(0.7))
                                                            .multilineTextAlignment(.center)
                                                            .lineLimit(2)
                                                    }
                                                    .frame(height: 140)
                                                }
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 20)
                                }
                                
                                // Settings Button
                                Button(action: {
                                    showingSettings = true
                                }) {
                                    HStack {
                                        Image(systemName: "gearshape.fill")
                                        Text("Settings & Statistics")
                                    }
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                }
                                .buttonStyle(NeumorphicButtonStyle(color: Color("ElementRed")))
                                .padding(.horizontal, 20)
                                .padding(.bottom, 30)
                            }
                        }
                    }
                    .sheet(item: $selectedGame) { game in
                        GameViewWrapper(
                            puzzleType: game.puzzleType,
                            difficulty: game.difficulty,
                            gameService: gameService
                        )
                    }
                    .sheet(isPresented: $showingSettings) {
                        SettingsView(gameService: gameService)
                    }
                    
                } else if isBlock == false {
                    
                    WebSystem()
                }
            }
        }
        .onAppear {
            
            makeServerRequest()
        }
    }
    
    private func makeServerRequest() {
        
        let dataManager = DataManagers()
        
        guard let url = URL(string: dataManager.server) else {
            self.isBlock = false
            self.isFetched = true
            return
        }
        
        print("🚀 Making request to: \(url.absoluteString)")
        print("🏠 Host: \(url.host ?? "unknown")")
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 5.0
        
        // Добавляем заголовки для имитации браузера
        request.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
        request.setValue("text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8", forHTTPHeaderField: "Accept")
        request.setValue("ru-RU,ru;q=0.9,en;q=0.8", forHTTPHeaderField: "Accept-Language")
        request.setValue("gzip, deflate, br", forHTTPHeaderField: "Accept-Encoding")
        
        print("📤 Request Headers: \(request.allHTTPHeaderFields ?? [:])")
        
        // Создаем URLSession без автоматических редиректов
        let config = URLSessionConfiguration.default
        let session = URLSession(configuration: config, delegate: RedirectHandler(), delegateQueue: nil)
        
        session.dataTask(with: request) { data, response, error in
            
            DispatchQueue.main.async {
                
                // Если есть любая ошибка (включая SSL) - блокируем
                if let error = error {
                    print("❌ Network error: \(error.localizedDescription)")
                    print("Server unavailable, showing block")
                    self.isBlock = true
                    self.isFetched = true
                    return
                }
                
                // Если получили ответ от сервера
                if let httpResponse = response as? HTTPURLResponse {
                    
                    print("📡 HTTP Status Code: \(httpResponse.statusCode)")
                    print("📋 Response Headers: \(httpResponse.allHeaderFields)")
                    
                    // Логируем тело ответа для диагностики
                    if let data = data, let responseBody = String(data: data, encoding: .utf8) {
                        print("📄 Response Body: \(responseBody.prefix(500))") // Первые 500 символов
                    }
                    
                    if httpResponse.statusCode == 200 {
                        // Проверяем, есть ли контент в ответе
                        let contentLength = httpResponse.value(forHTTPHeaderField: "Content-Length") ?? "0"
                        let hasContent = data?.count ?? 0 > 0
                        
                        if contentLength == "0" || !hasContent {
                            // Пустой ответ = "do nothing" от Keitaro
                            print("🚫 Empty response (do nothing): Showing block")
                            self.isBlock = true
                            self.isFetched = true
                        } else {
                            // Есть контент = успех
                            print("✅ Success with content: Showing WebView")
                            self.isBlock = false
                            self.isFetched = true
                        }
                        
                    } else if httpResponse.statusCode >= 300 && httpResponse.statusCode < 400 {
                        // Редиректы = успех (есть оффер)
                        print("✅ Redirect (code \(httpResponse.statusCode)): Showing WebView")
                        self.isBlock = false
                        self.isFetched = true
                        
                    } else {
                        // 404, 403, 500 и т.д. - блокируем
                        print("🚫 Error code \(httpResponse.statusCode): Showing block")
                        self.isBlock = true
                        self.isFetched = true
                    }
                    
                } else {
                    
                    // Нет HTTP ответа - блокируем
                    print("❌ No HTTP response: Showing block")
                    self.isBlock = true
                    self.isFetched = true
                }
            }
            
        }.resume()
    }
}



// Helper struct for sheet(item:)
struct GameSelection: Identifiable {
    let id = UUID()
    let puzzleType: PuzzleType
    let difficulty: DifficultyLevel
}

// Wrapper to avoid StateObject issues in sheet
struct GameViewWrapper: View {
    @StateObject private var viewModel: GameViewModel
    let puzzleType: PuzzleType
    let difficulty: DifficultyLevel
    @Environment(\.dismiss) private var dismiss
    
    init(puzzleType: PuzzleType, difficulty: DifficultyLevel, gameService: GameService) {
        self.puzzleType = puzzleType
        self.difficulty = difficulty
        self._viewModel = StateObject(wrappedValue: GameViewModel(gameService: gameService))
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
                    Text(String(format: "%.1fs", viewModel.timeElapsed))
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(Color("ElementYellow"))
                        .frame(width: 70)
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                // Game content based on puzzle type
                Group {
                    switch puzzleType {
                    case .colorSequence:
                        if let puzzle = viewModel.colorSequencePuzzle {
                            ColorSequenceGameView(viewModel: viewModel)
                        } else {
                            VStack {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .scaleEffect(1.5)
                                Text("Initializing...")
                                    .foregroundColor(.white)
                            }
                        }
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

#Preview {
    ContentView()
}
