import SwiftUI
import Combine

// MARK: - Encourage Messages
let encourageMessages = ["Great! 🎯", "Super! ⚡", "Excellent! 🔥", "Amazing! 💥", "Perfect! ✨", "Boom! 💪", "Nice! 🚀"]

// MARK: - Button Model
struct GameButton: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var isRed: Bool
}

// MARK: - Glass Modifier
struct GlassCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 25)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.5), Color.white.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: .black.opacity(0.2), radius: 20, x: 0, y: 10)
            )
    }
}

extension View {
    func glassCard() -> some View {
        modifier(GlassCard())
    }
}

// MARK: - Encourage Popup View
struct EncouragePopup: View {
    let message: String

    var body: some View {
        Text(message)
            .font(.system(size: 22, weight: .black, design: .rounded))
            .foregroundStyle(
                LinearGradient(
                    colors: [Color.yellow, Color.orange],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        Capsule()
                            .stroke(Color.yellow.opacity(0.5), lineWidth: 1)
                    )
                    .shadow(color: .orange.opacity(0.4), radius: 12)
            )
            .transition(.asymmetric(
                insertion: .scale(scale: 0.5).combined(with: .opacity),
                removal: .move(edge: .top).combined(with: .opacity)
            ))
    }
}

// MARK: - Press Scale Button Style
struct TapScaleStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.88 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Main Content View
struct TapFrenzyView: View {
    @ObservedObject var vm: TapFrenzyVM
    @Environment(\.dismiss) var dismiss
    @State private var showResult = false
    
    @State private var gameStartDate: Date = Date()
    @State private var points = 0
    @State private var timeRemaining = 20
    @State private var gameStarted = false
    @State private var gameOver = false
    @State private var newHighScore = false
    @State private var buttons: [GameButton] = []
    @State private var baseSize: CGFloat = 130
    @State private var currentMessage: String? = nil
    
    @State private var playAreaSize: CGSize = .zero
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            meshBackground

            VStack(spacing: 0) {
                // Top HUD with Back Button
                HStack {
                    // Back Button
                    Button(action: { dismiss() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Back")
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(.white.opacity(0.7))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial)
                        .cornerRadius(8)
                    }
                    
                    Spacer()
                    
                    // Score
                    Label("\(points)", systemImage: "star.fill")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                        )
                }
                .padding(.horizontal, 24)
                .padding(.top, 60)
                .padding(.bottom, 12)

                // Rest of HUD
                HStack {
                    VStack(spacing: 1) {
                        Text("BEST")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.35))
                            .tracking(1)
                        Text("\(vm.highScore)")
                            .font(.system(size: 16, weight: .black, design: .rounded))
                            .foregroundStyle(
                                LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                            )
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.yellow.opacity(0.10))
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(Color.yellow.opacity(0.25), lineWidth: 1))

                    Spacer()

                    HStack(spacing: 6) {
                        Image(systemName: "timer")
                            .foregroundColor(timeRemaining <= 5 ? .red : .white)
                        Text("\(timeRemaining)s")
                            .font(.system(size: 20, weight: .bold, design: .rounded))
                            .foregroundColor(timeRemaining <= 5 ? .red : .white)
                            .animation(.easeInOut, value: timeRemaining)
                            .scaleEffect(timeRemaining <= 5 ? 1.2 : 1.0)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
                .background(Color.black.opacity(0.30))
                .overlay(
                    Divider()
                        .background(Color.white.opacity(0.08)),
                    alignment: .bottom
                )

                // Play Area
                GeometryReader { playAreaGeom in
                    ZStack {
                        if let msg = currentMessage {
                            EncouragePopup(message: msg)
                                .zIndex(10)
                                .position(x: playAreaGeom.size.width / 2, y: 60)
                                .animation(.spring(response: 0.3), value: currentMessage)
                        }

                        ForEach(buttons) { btn in
                            gameButtonView(btn: btn, playAreaSize: playAreaGeom.size)
                        }

                        if !gameStarted && !gameOver {
                            startPrompt(in: playAreaGeom.size)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if !gameStarted && !gameOver {
                            gameStarted = true
                            gameStartDate = Date()
                        }
                    }
                    .onAppear {
                        if playAreaGeom.size != .zero {
                            self.playAreaSize = playAreaGeom.size
                            spawnSingleButton(in: playAreaGeom.size)
                        }
                    }
                    .onChange(of: playAreaGeom.size) { newSize in
                        guard newSize != .zero else { return }
                        let wasZero = (self.playAreaSize == .zero)
                        self.playAreaSize = newSize
                        if wasZero || buttons.isEmpty {
                            spawnSingleButton(in: newSize)
                        }
                    }
                }
            }
            .blur(radius: gameOver ? 6 : 0)

            if gameOver {
                scoreOverlay(in: playAreaSize)
            }
        }
        .onAppear {
            points = 0
            timeRemaining = 20
            baseSize = 130
            gameStarted = false
            gameOver = false
            currentMessage = nil
            newHighScore = false
            vm.score = 0
            vm.timeRemaining = 20
            vm.isGameActive = false
            showResult = false
            if playAreaSize != .zero {
                spawnSingleButton(in: playAreaSize)
            }
        }
        .onReceive(timer) { _ in
            guard gameStarted && !gameOver else { return }
            tickGame(in: playAreaSize)
        }
        .ignoresSafeArea()
        .toolbar(.hidden, for: .tabBar)
        .navigationBarHidden(true)
    }

    // MARK: - Background
    var meshBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.18),
                    Color(red: 0.08, green: 0.04, blue: 0.25),
                    Color(red: 0.02, green: 0.10, blue: 0.22)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color.purple.opacity(0.25))
                .frame(width: 340, height: 340)
                .blur(radius: 80)
                .offset(x: -100, y: -180)

            Circle()
                .fill(Color.cyan.opacity(0.18))
                .frame(width: 280, height: 280)
                .blur(radius: 70)
                .offset(x: 130, y: 240)

            Circle()
                .fill(Color.indigo.opacity(0.20))
                .frame(width: 200, height: 200)
                .blur(radius: 60)
                .offset(x: 60, y: 100)
        }
        .ignoresSafeArea()
    }

    // MARK: - Start Prompt
    func startPrompt(in size: CGSize) -> some View {
        VStack(spacing: 14) {
            Text("TAP FRENZY")
                .font(.system(size: 36, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing)
                )
            Text("Tap the 🟢 green button to earn points\nAvoid the 🔴 red button!")
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
            Text("Tap anywhere to begin")
                .font(.system(size: 13, weight: .regular, design: .rounded))
                .foregroundColor(.white.opacity(0.4))
                .padding(.top, 4)
        }
        .padding(30)
        .glassCard()
        .position(x: size.width / 2, y: size.height / 2)
    }

    // MARK: - Game Button View
    func gameButtonView(btn: GameButton, playAreaSize: CGSize) -> some View {
        let color: Color = btn.isRed ? .red : .green
        let glowColor: Color = btn.isRed ? Color.red.opacity(0.6) : Color.green.opacity(0.6)
        let label: String = btn.isRed ? "✕" : "✓"

        return Button(action: {
            handleTap(btn: btn, in: playAreaSize)
        }) {
            ZStack {
                Circle()
                    .fill(glowColor)
                    .blur(radius: 18)
                    .frame(width: btn.size + 24, height: btn.size + 24)

                Circle()
                    .fill(.ultraThinMaterial)
                    .overlay(
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [color.opacity(0.9), color.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 3
                            )
                    )
                    .frame(width: btn.size, height: btn.size)

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.55), color.opacity(0.25)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: btn.size - 8, height: btn.size - 8)

                Text(label)
                    .font(.system(size: btn.size * 0.36, weight: .black, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.4), radius: 4)
            }
        }
        .buttonStyle(TapScaleStyle())
        .disabled(gameOver)
        .transition(.scale.combined(with: .opacity))
        .position(x: btn.x, y: btn.y)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: btn.x)
        .animation(.spring(response: 0.25, dampingFraction: 0.7), value: btn.y)
        .animation(.easeInOut(duration: 0.3), value: btn.size)
    }

    // MARK: - Score Overlay
    func scoreOverlay(in size: CGSize) -> some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()

            VStack(spacing: 22) {
                Text("🏆 GAME OVER 🏆")
                    .font(.system(size: 30, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                    )

                if newHighScore {
                    Text("🎉 NEW BEST!")
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundColor(.yellow)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .background(Color.yellow.opacity(0.18))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.yellow.opacity(0.5), lineWidth: 1))
                        .transition(.scale.combined(with: .opacity))
                }

                Text("Final Score")
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.55))

                Text("\(points)")
                    .font(.system(size: 86, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.cyan, .purple], startPoint: .top, endPoint: .bottom)
                    )

                HStack(spacing: 8) {
                    Image(systemName: "trophy.fill")
                        .foregroundColor(.yellow.opacity(0.7))
                        .font(.system(size: 13))
                    Text("Best: \(vm.highScore)")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundColor(.white.opacity(0.45))
                }

                Text(scoreTagline)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .italic()
                    .foregroundColor(.white.opacity(0.6))

                VStack(spacing: 12) {
                    Button(action: {
                        resetGame(in: size)
                    }) {
                        Text("Play Again")
                            .font(.system(size: 17, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: [Color.green.opacity(0.85), Color.cyan.opacity(0.7)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                            )
                            .shadow(color: .green.opacity(0.4), radius: 12)
                    }
                    .buttonStyle(TapScaleStyle())

                    Button(action: {
                        dismiss()
                    }) {
                        Text("Back to Home")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .foregroundColor(.white.opacity(0.5))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                }
                .padding(.horizontal, 10)
                .padding(.top, 4)

                ShareLink(
                    item: "I scored \(points) points in Tap Frenzy! 🎯 Can you beat me? #TapVerse",
                    subject: Text("My Tap Frenzy Score")
                ) {
                    HStack(spacing: 8) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 14, weight: .bold))
                        Text("Share Score")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                    }
                    .foregroundColor(.cyan)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background(Color.cyan.opacity(0.10))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.cyan.opacity(0.35), lineWidth: 1))
                }
                .padding(.horizontal, 10)
            }
            .padding(30)
            .glassCard()
            .padding(.horizontal, 36)
            .transition(.scale(scale: 0.8).combined(with: .opacity))
        }
    }

    // MARK: - Score Tagline
    var scoreTagline: String {
        switch points {
        case ..<0:   return "Better luck next time… 😅"
        case 0..<10: return "Keep practicing! 👍"
        case 10..<20: return "Getting there! 💪"
        case 20..<30: return "Nice work! 🔥"
        default:     return "Frenzy Master! 🚀"
        }
    }

    // MARK: - Game Logic

    func tickGame(in size: CGSize) {
        timeRemaining -= 1
        vm.timeRemaining = timeRemaining

        if baseSize > 55 { baseSize -= 4 }

        if Bool.random() && buttons.count == 1 {
            spawnTwoButtons(in: size)
        } else if Bool.random() && buttons.count == 2 {
            spawnSingleButton(in: size)
        } else {
            moveAllButtonsRandomly(in: size)
        }

        if timeRemaining == 0 {
            let isNewBest = points > vm.highScore
            vm.score = points
            vm.endGame()
            
            if isNewBest {
                newHighScore = true
            }
            
            withAnimation(.spring()) {
                gameOver = true
                showResult = true
            }
        }
    }

    func handleTap(btn: GameButton, in size: CGSize) {
        if !gameStarted {
            gameStarted = true
            gameStartDate = Date()
        }
        guard !gameOver else { return }

        if btn.isRed {
            points = max(points - 1, 0)
            hideEncourageMessage()
        } else {
            points += 1
            showEncourageMessage()
        }

        if Bool.random() {
            spawnTwoButtons(in: size)
        } else {
            spawnSingleButton(in: size)
        }
    }

    func showEncourageMessage() {
        let msg = encourageMessages.randomElement() ?? "Great!"
        withAnimation(.spring(response: 0.3)) {
            currentMessage = msg
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
            withAnimation(.easeOut(duration: 0.3)) {
                currentMessage = nil
            }
        }
    }

    func hideEncourageMessage() {
        withAnimation { currentMessage = nil }
    }

    // MARK: - Button Spawn Helpers

    func safeX(size: CGSize, pad: CGFloat) -> CGFloat {
        let minX = min(pad, size.width / 2)
        let maxX = max(size.width - pad, size.width / 2)
        return CGFloat.random(in: minX...maxX)
    }

    func safeY(size: CGSize, pad: CGFloat) -> CGFloat {
        let minY = min(pad + 10, size.height / 2)
        let maxY = max(size.height - pad - 40, size.height / 2)
        return CGFloat.random(in: minY...maxY)
    }

    func spawnSingleButton(in size: CGSize) {
        let sz = baseSize
        let pad = sz / 2 + 20
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            buttons = [
                GameButton(
                    x: safeX(size: size, pad: pad),
                    y: safeY(size: size, pad: pad),
                    size: sz,
                    isRed: false
                )
            ]
        }
    }

    func spawnTwoButtons(in size: CGSize) {
        let redSize  = baseSize + 18
        let greenSize = baseSize - 14

        let padR = redSize  / 2 + 20
        let padG = greenSize / 2 + 20

        let redBtn = GameButton(
            x: safeX(size: size, pad: padR),
            y: safeY(size: size, pad: padR),
            size: redSize,
            isRed: true
        )
        let greenBtn = GameButton(
            x: safeX(size: size, pad: padG),
            y: safeY(size: size, pad: padG),
            size: greenSize,
            isRed: false
        )
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            buttons = [redBtn, greenBtn]
        }
    }

    func moveAllButtonsRandomly(in size: CGSize) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            buttons = buttons.map { btn in
                let pad = btn.size / 2 + 20
                return GameButton(
                    x: safeX(size: size, pad: pad),
                    y: safeY(size: size, pad: pad),
                    size: btn.size,
                    isRed: btn.isRed
                )
            }
        }
    }

    // MARK: - Reset
    func resetGame(in size: CGSize) {
        withAnimation(.spring()) {
            points = 0
            timeRemaining = 20
            baseSize = 130
            gameStarted = false
            gameOver = false
            currentMessage = nil
            newHighScore = false
            vm.score = 0
            vm.timeRemaining = 20
            vm.isGameActive = false
            showResult = false
        }
        spawnSingleButton(in: size)
    }
}
