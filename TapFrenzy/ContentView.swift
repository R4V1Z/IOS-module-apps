import SwiftUI
import Combine
import UIKit

// The three states of the game
enum GamePhase {
    case idle      // waiting for the first tap
    case playing   // timer is running
    case over      // time's up
}

struct ContentView: View {

    // Game state
    @State private var phase: GamePhase = .idle
    @State private var score = 0
    @State private var timeRemaining: Double = 10
    @State private var endDate = Date()
    @State private var isNewBest = false

    // Round length (5s / 10s / 20s)
    @State private var roundLength = 10
    let roundOptions = [5, 10, 20]

    // Saved between launches
    @AppStorage("highScore") private var highScore = 0
    @AppStorage("gamesPlayed") private var gamesPlayed = 0

    // Ticks 20 times a second
    let ticker = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            AppBackground()

            VStack(spacing: 20) {
                Text("Tap Frenzy")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)

                Text("Score: \(score)")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.white)

                Text(timerLabel)
                    .font(.title2)
                    .foregroundColor(timerColor)

                ProgressView(value: timeFraction)
                    .tint(timerColor)

                Spacer()

                Button {
                    handleTap()
                } label: {
                    Text("TAP")
                        .font(.system(size: 30, weight: .black))
                        .foregroundColor(.init(white: 0.5))
                        .frame(width: 220, height: 220)
                        .background(Color.init(white: 0.9))
                        .clipShape(Circle())
                }
                .disabled(phase == .over)

                Spacer()

                Picker("Round length", selection: $roundLength) {
                    ForEach(roundOptions, id: \.self) { seconds in
                        Text("\(seconds)s").tag(seconds)
                    }
                }
                .pickerStyle(.segmented)
                .disabled(phase == .playing)
                .onChange(of: roundLength) { _, newValue in
                    if phase == .idle {
                        timeRemaining = Double(newValue)
                    }
                }

                HStack {
                    Text("Best: \(highScore)")
                    Spacer()
                    Text("Played: \(gamesPlayed)")
                }
                .foregroundColor(.white)
            }
            .padding()

            if phase == .over {
                gameOverCard
            }
        }
        .onReceive(ticker) { _ in
            tick()
        }
    }

    // MARK: - Game over popup

    var gameOverCard: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                Text("Time's up")
                    .font(.title)
                    .bold()
                Text("Your score: \(score)")
                    .font(.title2)
                if isNewBest {
                    Text("New best!")
                        .foregroundColor(.orange)
                }
                Text("Best: \(highScore)")

                Button("Play Again") {
                    resetGame()
                }
                .buttonStyle(.borderedProminent)
                .tint(.pink)
            }
            .padding(30)
            .background(Color.white)
            .cornerRadius(20)
            .foregroundColor(.black)
        }
    }

    // MARK: - Helpers

    var timeFraction: Double {
        max(0, min(1, timeRemaining / Double(roundLength)))
    }

    // green, then orange, then red as time runs out
    var timerColor: Color {
        if timeFraction > 0.5 {
            return .green
        } else if timeFraction > 0.25 {
            return .orange
        } else {
            return .red
        }
    }

    var timerLabel: String {
        switch phase {
        case .idle:    return "Tap to start"
        case .playing: return String(format: "%.1fs", timeRemaining)
        case .over:    return "0.0s"
        }
    }

    // MARK: - Game logic

    func handleTap() {
        switch phase {
        case .idle:
            startGame()
            addPoint()      // first tap counts too
        case .playing:
            addPoint()
        case .over:
            break
        }
    }

    func startGame() {
        score = 0
        isNewBest = false
        timeRemaining = Double(roundLength)
        endDate = Date().addingTimeInterval(Double(roundLength))
        phase = .playing
    }

    func addPoint() {
        score += 1
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func tick() {
        guard phase == .playing else { return }
        timeRemaining = max(0, endDate.timeIntervalSinceNow)
        if timeRemaining <= 0 {
            endGame()
        }
    }

    func endGame() {
        phase = .over
        gamesPlayed += 1
        if score > highScore {
            highScore = score
            isNewBest = true
        }
    }

    func resetGame() {
        score = 0
        isNewBest = false
        timeRemaining = Double(roundLength)
        phase = .idle
    }
}

#Preview {
    ContentView()
}
