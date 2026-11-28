//
//  LightItUpView.swift
//  TapFrenzy
//
//  A grid of cards. Every second or so one card lights up.
//  Tap it before it goes dark to score. Tapping a wrong card, or
//  letting the lit card go dark, costs a life. 3 lives per round.
//  As the round goes on the Level changes: more cards, shorter window.
//

import SwiftUI
import Combine
#if canImport(UIKit)
import UIKit
#endif

struct LightItUpView: View {

    @Environment(\.dismiss) private var dismiss

    // Round setup (round length is chosen in Settings on the Home screen)
    @AppStorage("roundLength") private var roundLength = 60
    private let maxLives = 3

    // Persisted across launches (Tap Frenzy uses "highScore")
    @AppStorage("lightItUpHighScore") private var highScore = 0

    // Game state (GamePhase comes from Tutorial 1: idle → playing → over)
    @State private var phase: GamePhase = .idle
    @State private var level: Level = .l1
    @State private var cards: [Card] = []
    @State private var score = 0
    @State private var lives = 3
    @State private var timeRemaining: Double = 60
    @State private var isNewBest = false

    // Timing
    @State private var startDate = Date()
    @State private var litUntil: Date?            // when the lit card goes dark
    @State private var nextLightAt = Date()       // when the next card lights up
    @State private var lastLitIndex: Int?

    // Feedback flash: green on a correct tap, red on a wrong one
    @State private var flashID: UUID?
    @State private var flashIsGood = true

    // "Level 2!" banner
    @State private var showBanner = false
    @State private var bannerUntil = Date.distantPast

    // Ticks 20× a second. Drives the clock, the lit window and the next light.
    private let ticker = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            let isLandscape = geo.size.width > geo.size.height

            ZStack {
                AppBackground()

                Group {
                    if isLandscape {
                        HStack(spacing: 32) {
                            VStack(spacing: 20) {
                                header
                                hud
                                timerView
                            }
                            .frame(maxWidth: 300)
                            grid(landscape: true)
                        }
                    } else {
                        VStack(spacing: 20) {
                            header
                            hud
                            timerView
                            grid(landscape: false)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)

                if showBanner {
                    levelBanner
                        .transition(.scale(scale: 0.6).combined(with: .opacity))
                }

                if phase == .over {
                    roundOverCard
                        .transition(.scale(scale: 0.85).combined(with: .opacity))
                }
            }
        }
        .onAppear(perform: resetGame)
        .onReceive(ticker) { now in tick(now) }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: phase)
    }

    // MARK: - Pieces of the UI

    private var header: some View {
        Text("Light It Up")
            .font(.system(size: 34, weight: .heavy, design: .rounded))
            .foregroundStyle(.white)
    }

    /// Score · Level · Lives
    private var hud: some View {
        HStack {
            stat("SCORE") {
                Text("\(score)")
                    .contentTransition(.numericText())
            }
            stat("LEVEL") {
                Text("\(level.rawValue)")
                    .foregroundStyle(level.color)
            }
            stat("LIVES") {
                HStack(spacing: 4) {
                    ForEach(0..<maxLives, id: \.self) { i in
                        Image(systemName: i < lives ? "heart.fill" : "heart")
                    }
                }
                .font(.title3)
                .foregroundStyle(.pink)
            }
        }
    }

    private func stat<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption.weight(.semibold))
                .tracking(2)
                .foregroundStyle(.white.opacity(0.6))
            content()
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(.white)
                .frame(height: 40)
        }
        .frame(maxWidth: .infinity)
    }

    private var timerView: some View {
        VStack(spacing: 8) {
            Text(timerLabel)
                .font(.title3.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(phase == .playing ? timerColor : .white.opacity(0.7))

            GeometryReader { bar in
                ZStack(alignment: .leading) {
                    Capsule().fill(.white.opacity(0.15))
                    Capsule()
                        .fill(timerColor)
                        .frame(width: bar.size.width * timeFraction)
                }
            }
            .frame(height: 8)
        }
    }

    /// The cards. Sized to fit whatever space is left, so the grid
    /// reflows in portrait and landscape.
    private func grid(landscape: Bool) -> some View {
        GeometryReader { area in
            let spacing: CGFloat = 14
            let cols = level.columns(landscape: landscape)
            let rows = max(1, (cards.count + cols - 1) / cols)
            let side = max(0, min(
                (area.size.width - spacing * CGFloat(cols - 1)) / CGFloat(cols),
                (area.size.height - spacing * CGFloat(rows - 1)) / CGFloat(rows)
            ))

            LazyVGrid(columns: Array(repeating: GridItem(.fixed(side), spacing: spacing), count: cols),
                      spacing: spacing) {
                ForEach(cards) { card in
                    cardView(card)
                        .frame(width: side, height: side)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func cardView(_ card: Card) -> some View {
        let glow = level.color
        let flash: Color? = (flashID == card.id) ? (flashIsGood ? .green : .red) : nil

        return Button {
            handleTap(card)
        } label: {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(flash ?? (card.isLit ? glow : .white.opacity(0.10)))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(.white.opacity(card.isLit ? 0 : 0.12), lineWidth: 1)
                )
                .shadow(color: card.isLit ? glow.opacity(0.7) : .clear, radius: 18)
                .scaleEffect(card.isLit ? 1.08 : 1)
                .animation(.easeInOut(duration: 0.15), value: card.isLit)
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(phase == .over)
        .accessibilityLabel(card.isLit ? "Lit card" : "Card")
    }

    private var levelBanner: some View {
        Text("Level \(level.rawValue)!")
            .font(.system(size: 44, weight: .heavy, design: .rounded))
            .foregroundStyle(level.color)
            .padding(.horizontal, 32)
            .padding(.vertical, 18)
            .background(.ultraThinMaterial, in: Capsule())
            .allowsHitTesting(false)
    }

    private var roundOverCard: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()

            VStack(spacing: 14) {
                Text("Round Over")
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                Text(lives == 0 ? "Out of lives" : "Time's up")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text("FINAL SCORE")
                    .font(.caption.weight(.semibold))
                    .tracking(2)
                    .foregroundStyle(.secondary)
                Text("\(score)")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .monospacedDigit()
                if isNewBest {
                    Text("🎉 New best!")
                        .font(.headline)
                        .foregroundStyle(.orange)
                }
                Text("Best: \(highScore)")
                    .font(.headline)
                    .foregroundStyle(.secondary)

                Button(action: resetGame) {
                    Text("Play Again")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(.cyan)
                .padding(.top, 6)

                Button("Home") { dismiss() }
                    .font(.headline)
                    .tint(Color.secondary)
            }
            .padding(28)
            .frame(maxWidth: 320)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .padding(32)
        }
    }

    // MARK: - Derived values

    private var timeFraction: CGFloat {
        CGFloat(max(0, min(1, timeRemaining / Double(roundLength))))
    }

    private var timerColor: Color {
        timeFraction > 0.5 ? .green : (timeFraction > 0.25 ? .orange : .red)
    }

    private var timerLabel: String {
        switch phase {
        case .idle:    return "tap any card to start"
        case .playing: return String(format: "%.1fs", timeRemaining)
        case .over:    return "0.0s"
        }
    }

    // MARK: - Game logic

    private func handleTap(_ card: Card) {
        switch phase {
        case .idle:
            startGame()
        case .playing:
            if card.isLit { hit(card) } else { miss(card.id) }
        case .over:
            break
        }
    }

    private func startGame() {
        let now = Date()
        score = 0
        lives = maxLives
        isNewBest = false
        startDate = now
        timeRemaining = Double(roundLength)
        nextLightAt = now.addingTimeInterval(0.5)
        phase = .playing
    }

    /// Runs on every timer tick.
    private func tick(_ now: Date) {
        updateBanner(now)
        guard phase == .playing else { return }

        let elapsed = now.timeIntervalSince(startDate)
        timeRemaining = max(0, Double(roundLength) - elapsed)
        if timeRemaining <= 0 { endGame(); return }

        // Level up? The grid reflows because the card count comes from the level.
        let newLevel = Level(progress: elapsed / Double(roundLength))
        if newLevel != level {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) { setLevel(newLevel) }
            bannerUntil = now.addingTimeInterval(1.0)
            nextLightAt = now.addingTimeInterval(1.0)
            return
        }

        // The lit card went dark before it was tapped → missed.
        if let litUntil, now >= litUntil, let lit = cards.first(where: \.isLit) {
            darken(now)
            miss(lit.id)
            return
        }

        // Time to light the next card?
        if litUntil == nil, now >= nextLightAt {
            lightRandomCard(now)
        }
    }

    private func lightRandomCard(_ now: Date) {
        guard !cards.isEmpty else { return }
        var index = Int.random(in: 0..<cards.count)
        if cards.count > 1, index == lastLitIndex {
            index = (index + 1) % cards.count      // never the same card twice in a row
        }
        cards[index].isLit = true
        lastLitIndex = index
        litUntil = now.addingTimeInterval(level.litWindow)
    }

    /// Switches level and deals a fresh set of cards for it.
    private func setLevel(_ newLevel: Level) {
        level = newLevel
        cards = (0..<newLevel.gridCount).map { _ in Card() }
        litUntil = nil
        lastLitIndex = nil
    }

    private func updateBanner(_ now: Date) {
        let show = now < bannerUntil
        if show != showBanner {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { showBanner = show }
        }
    }

    /// Turns every card off and schedules the next one.
    private func darken(_ now: Date) {
        for i in cards.indices { cards[i].isLit = false }
        litUntil = nil
        nextLightAt = now.addingTimeInterval(Double.random(in: 0.3...0.7))
    }

    private func hit(_ card: Card) {
        score += 1
        flash(card.id, good: true)
        haptic()
        darken(Date())
    }

    private func miss(_ id: UUID) {
        flash(id, good: false)
        haptic(heavy: true)
        lives -= 1
        if lives <= 0 { endGame() }
    }

    private func flash(_ id: UUID, good: Bool) {
        flashIsGood = good
        withAnimation(.easeOut(duration: 0.1)) { flashID = id }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
            if flashID == id {
                withAnimation(.easeIn(duration: 0.2)) { flashID = nil }
            }
        }
    }

    private func endGame() {
        for i in cards.indices { cards[i].isLit = false }
        litUntil = nil
        bannerUntil = .distantPast
        phase = .over
        if score > highScore {
            highScore = score
            isNewBest = true
        }
    }

    private func resetGame() {
        score = 0
        isNewBest = false
        lives = maxLives
        timeRemaining = Double(roundLength)
        setLevel(.l1)
        flashID = nil
        phase = .idle
    }

    private func haptic(heavy: Bool = false) {
        #if canImport(UIKit)
        UIImpactFeedbackGenerator(style: heavy ? .heavy : .light).impactOccurred()
        #endif
    }
}

#Preview {
    LightItUpView()
}
