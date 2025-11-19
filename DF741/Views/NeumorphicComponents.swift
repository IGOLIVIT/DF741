//
//  NeumorphicComponents.swift
//  NeumaPuzzles
//
//  Created on 2025
//

import SwiftUI

// MARK: - Neumorphic Button Style
struct NeumorphicButtonStyle: ButtonStyle {
    var color: Color = Color("ElementRed")
    var isPressed: Bool = false
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding()
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(color)
                        .shadow(color: .black.opacity(0.5), radius: configuration.isPressed ? 2 : 8, x: configuration.isPressed ? 2 : 6, y: configuration.isPressed ? 2 : 6)
                        .shadow(color: .white.opacity(0.05), radius: configuration.isPressed ? 2 : 8, x: configuration.isPressed ? -2 : -6, y: configuration.isPressed ? -2 : -6)
                }
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.3), value: configuration.isPressed)
    }
}

// MARK: - Neumorphic Card
struct NeumorphicCard<Content: View>: View {
    var color: Color = Color("BackgroundRed")
    let content: Content
    
    init(color: Color = Color("BackgroundRed"), @ViewBuilder content: () -> Content) {
        self.color = color
        self.content = content()
    }
    
    var body: some View {
        content
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(color)
                    .shadow(color: .black.opacity(0.6), radius: 10, x: 8, y: 8)
                    .shadow(color: .white.opacity(0.05), radius: 10, x: -8, y: -8)
            )
    }
}

// MARK: - Neumorphic Toggle
struct NeumorphicToggle: View {
    @Binding var isOn: Bool
    var label: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
            
            Spacer()
            
                ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(isOn ? Color("ElementYellow") : Color("BackgroundDark"))
                    .frame(width: 50, height: 28)
                    .shadow(color: .black.opacity(0.5), radius: 4, x: 2, y: 2)
                    .shadow(color: .white.opacity(0.05), radius: 4, x: -2, y: -2)
                
                Circle()
                    .fill(Color.white)
                    .frame(width: 22, height: 22)
                    .offset(x: isOn ? 10 : -10)
                    .animation(.spring(response: 0.3), value: isOn)
            }
            .onTapGesture {
                isOn.toggle()
            }
        }
    }
}

// MARK: - Neumorphic Progress Bar
struct NeumorphicProgressBar: View {
    var progress: Double // 0.0 to 1.0
    var height: CGFloat = 12
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(Color("BackgroundDark"))
                    .frame(height: height)
                    .shadow(color: .black.opacity(0.6), radius: 4, x: 2, y: 2)
                    .shadow(color: .white.opacity(0.05), radius: 4, x: -2, y: -2)
                
                // Progress
                RoundedRectangle(cornerRadius: height / 2)
                    .fill(
                        LinearGradient(
                            colors: [Color("ElementRed"), Color("ElementYellow")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geometry.size.width * CGFloat(progress), height: height)
                    .shadow(color: Color("ElementYellow").opacity(0.5), radius: 4)
            }
        }
        .frame(height: height)
    }
}

// MARK: - Neumorphic Text Field
struct NeumorphicTextField: View {
    var placeholder: String
    @Binding var text: String
    
    var body: some View {
        TextField(placeholder, text: $text)
            .padding()
            .foregroundColor(.white)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color("BackgroundDark"))
                    .shadow(color: .black.opacity(0.7), radius: 4, x: 4, y: 4)
                    .shadow(color: .white.opacity(0.05), radius: 4, x: -4, y: -4)
            )
    }
}

// MARK: - Neumorphic Circle Button
struct NeumorphicCircleButton: View {
    var icon: String
    var color: Color = Color("ElementRed")
    var size: CGFloat = 50
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(color)
                    .frame(width: size, height: size)
                    .shadow(color: .black.opacity(0.5), radius: 6, x: 4, y: 4)
                    .shadow(color: .white.opacity(0.05), radius: 6, x: -4, y: -4)
                
                Image(systemName: icon)
                    .font(.system(size: size * 0.4, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
    }
}

// MARK: - Neumorphic Grid Cell
struct NeumorphicGridCell: View {
    var color: Color
    var isSelected: Bool = false
    var size: CGFloat = 60
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(color)
                .frame(width: size, height: size)
                .shadow(color: .black.opacity(isSelected ? 0.8 : 0.5), radius: isSelected ? 4 : 8, x: 4, y: 4)
                .shadow(color: .white.opacity(0.05), radius: isSelected ? 4 : 8, x: -4, y: -4)
            
            if isSelected {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color("ElementYellow"), lineWidth: 3)
                    .frame(width: size, height: size)
            }
        }
        .scaleEffect(isSelected ? 0.95 : 1.0)
        .animation(.spring(response: 0.3), value: isSelected)
    }
}

// MARK: - Animated Gradient Background
struct AnimatedGradientBackground: View {
    @State private var animateGradient = false
    
    var body: some View {
        LinearGradient(
            colors: [Color("BackgroundDark"), Color("BackgroundRed"), Color("BackgroundDark")],
            startPoint: animateGradient ? .topLeading : .bottomLeading,
            endPoint: animateGradient ? .bottomTrailing : .topTrailing
        )
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 3.0).repeatForever(autoreverses: true)) {
                animateGradient.toggle()
            }
        }
    }
}

// MARK: - Floating Particle Effect
struct FloatingParticle: View {
    @State private var offset: CGFloat = 0
    @State private var opacity: Double = 0
    let delay: Double
    
    var body: some View {
        Circle()
            .fill(Color("ElementYellow"))
            .frame(width: 8, height: 8)
            .opacity(opacity)
            .offset(y: offset)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 2.0)
                    .repeatForever(autoreverses: true)
                    .delay(delay)
                ) {
                    offset = -100
                    opacity = 0.6
                }
            }
    }
}

// MARK: - Score Display
struct ScoreDisplay: View {
    var score: Int
    var label: String = "Score"
    
    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.white.opacity(0.7))
            
            Text("\(score)")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Color("ElementYellow"))
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color("BackgroundRed"))
                .shadow(color: .black.opacity(0.5), radius: 8, x: 4, y: 4)
                .shadow(color: .white.opacity(0.05), radius: 8, x: -4, y: -4)
        )
    }
}

