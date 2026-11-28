import SwiftUI
import Combine
import UIKit

struct LightItUpView: View {

    @Environment(\.dismiss) private var dismiss

    // Settings and saved score
    @AppStorage("roundLength") private var roundLength = 60
    @AppStorage("lightItUpHighScore") private var highScore = 0
    let maxLives = 3

    // Game state
    @State private var phase: GamePhase = .idle
    @State private var level: Level = .l1
    @State private var cards: [Card] = []
    @State private var score = 0
    @State private var lives = 3
    @State private var timeRemaining: Double = 60
    @State private var isNewBest = false

    // Timing
    @State private var startDate = Date()
    @State private var litUntil: Date?
    @State private var nextLightAt = Date()
    @State private var lastLitIndex: Int?

    // Green / red flash on a tapped card
    @State private var flashID: UUID?
    @State private var flashIsGood = true

    // "Level 2!" message
    @State private var showBanner = false
    @State private var bannerUntil = Date.distantPast

    // Ticks 20 times a second
    let ticker = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            AppBackground()

            VStack(spacing: 16) {
                Text("Light It Up")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(.white)

                // Score, level and lives
                HStack {
                    Text("Score: \(score)")
                    Spacer()
                    Text("Level: \(level.rawValue)")
                        .foregroundColor(level.color)
                    Spacer()
                    HStack(spacing: 2) {
                        ForEach(0..<maxLives, id: \.self) { i in
                            Image(systemName: i < lives ? "heart.fill" : "heart")
                        }
                    }
                    .foregroundColor(.pink)
                }
                .font(.headline)
                .foregroundColor(.white)

                Text(timerLabel)
                    .font(.title2)
                    .foregroundColor(timerColor)

                ProgressView(value: timeFraction)
                    .tint(timerColor)

                // The cards
                let columns = Array(repeating: GridItem(.flexible(), spacing: 12),
                                    count: level.columns(landscape: false))
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(cards) { card in
                        cardView(card)
                    }
                }
                .padding(.horizontal, 20)

                Spacer()
            }
            .padding()

            if showBanner {
                Text("Level \(level.rawValue)!")
                    .font(.system(size: 44, weight: .heavy))
                    .foregroundColor(level.color)
                    .padding()
                    .background(Color.black.opacity(0.7))
                    .cornerRadius(20)
            }

            if phase == .over {
                roundOverCard
            }
        }
        .onAppear {
            resetGame()
        }
        .onReceive(ticker) { now in
            tick(now)
        }
    }

    // MARK: - Views

    func cardView(_ card: Card) -> some View {
        var color = Color.white.opacity(0.15)
        if card.isLit {
            color = level.color
        }
        if flashID == card.id {
            color = flashIsGood ? .green : .red
        }

        return Button {
            handleTap(card)
        } label: {
            RoundedRectangle(cornerRadius: 16)
                .fill(color)
                .aspectRatio(1, contentMode: .fit)
        }
        .buttonStyle(.plain)
        .disabled(phase == .over)
    }

    var roundOverCard: some View {
        ZStack {
            Color.black.opacity(0.6)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                Text("Round Over")
                    .font(.title)
                    .bold()
                Text(lives == 0 ? "Out of lives" : "Time's up")
                Text("Final score: \(score)")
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
                .tint(.blue)

                Button("Home") {
                    dismiss()
                }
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
        case .idle:    return "Tap any card to start"
        case .playing: return String(format: "%.1fs", timeRemaining)
        case .over:    return "0.0s"
        }
    }

    // MARK: - Game logic

    func handleTap(_ card: Card) {
        switch phase {
        case .idle:
            startGame()
        case .playing:
            if card.isLit {
                hit(card)
            } else {
                miss(card.id)
            }
        case .over:
            break
        }
    }

    func startGame() {
        let now = Date()
        score = 0
        lives = maxLives
        isNewBest = false
        startDate = now
        timeRemaining = Double(roundLength)
        nextLightAt = now.addingTimeInterval(0.5)
        phase = .playing
    }

    // Runs 20 times a second
    func tick(_ now: Date) {
        updateBanner(now)
        guard phase == .playing else { return }

        let elapsed = now.timeIntervalSince(startDate)
        timeRemaining = max(0, Double(roundLength) - elapsed)
        if timeRemaining <= 0 {
            endGame()
            return
        }

        // Level up?
        let newLevel = Level(progress: elapsed / Double(roundLength))
        if newLevel != level {
            setLevel(newLevel)
            bannerUntil = now.addingTimeInterval(1.0)
            nextLightAt = now.addingTimeInterval(1.0)
            return
        }

        // The lit card went dark before it was tapped
        if let litUntil, now >= litUntil, let lit = cards.first(where: { $0.isLit }) {
            darken(now)
            miss(lit.id)
            return
        }

        // Time to light a card?
        if litUntil == nil && now >= nextLightAt {
            lightRandomCard(now)
        }
    }

    func lightRandomCard(_ now: Date) {
        if cards.isEmpty { return }
        var index = Int.random(in: 0..<cards.count)
        if cards.count > 1 && index == lastLitIndex {
            index = (index + 1) % cards.count   // not the same card twice
        }
        cards[index].isLit = true
        lastLitIndex = index
        litUntil = now.addingTimeInterval(level.litWindow)
    }

    // New level = new set of cards
    func setLevel(_ newLevel: Level) {
        level = newLevel
        cards = (0..<newLevel.gridCount).map { _ in Card() }
        litUntil = nil
        lastLitIndex = nil
    }

    func updateBanner(_ now: Date) {
        showBanner = now < bannerUntil
    }

    // Turn all cards off and pick a time for the next one
    func darken(_ now: Date) {
        for i in cards.indices {
            cards[i].isLit = false
        }
        litUntil = nil
        nextLightAt = now.addingTimeInterval(Double.random(in: 0.3...0.7))
    }

    func hit(_ card: Card) {
        score += 1
        flash(card.id, good: true)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        darken(Date())
    }

    func miss(_ id: UUID) {
        flash(id, good: false)
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        lives -= 1
        if lives <= 0 {
            endGame()
        }
    }

    func flash(_ id: UUID, good: Bool) {
        flashIsGood = good
        flashID = id
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            if flashID == id {
                flashID = nil
            }
        }
    }

    func endGame() {
        for i in cards.indices {
            cards[i].isLit = false
        }
        litUntil = nil
        bannerUntil = .distantPast
        phase = .over
        if score > highScore {
            highScore = score
            isNewBest = true
        }
    }

    func resetGame() {
        score = 0
        isNewBest = false
        lives = maxLives
        timeRemaining = Double(roundLength)
        setLevel(.l1)
        flashID = nil
        phase = .idle
    }
}

#Preview {
    LightItUpView()
}
