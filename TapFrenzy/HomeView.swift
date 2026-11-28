//
//  HomeView.swift
//  TapFrenzy
//
//  The Home screen. Pick a mode: Tap Frenzy (Tutorial 1) or Light It Up.
//

import SwiftUI

struct HomeView: View {

    // Best score for each mode (saved with @AppStorage)
    @AppStorage("highScore") private var tapFrenzyBest = 0
    @AppStorage("lightItUpHighScore") private var lightItUpBest = 0
    @AppStorage("roundLength") private var roundLength = 60

    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                let isLandscape = geo.size.width > geo.size.height
                let buttons = isLandscape
                    ? AnyLayout(HStackLayout(spacing: 16))
                    : AnyLayout(VStackLayout(spacing: 16))

                ZStack {
                    AppBackground()

                    VStack(spacing: isLandscape ? 20 : 32) {
                        VStack(spacing: 6) {
                            Text("Tap Games")
                                .font(.system(size: 44, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                            Text("Pick a mode")
                                .font(.headline)
                                .foregroundStyle(.white.opacity(0.6))
                        }

                        buttons {
                            NavigationLink {
                                ContentView()
                            } label: {
                                ModeButton(title: "Tap Frenzy",
                                           subtitle: "Tap as fast as you can",
                                           icon: "hand.tap.fill",
                                           color: .pink,
                                           best: tapFrenzyBest)
                            }

                            NavigationLink {
                                LightItUpView()
                            } label: {
                                ModeButton(title: "Light It Up",
                                           subtitle: "Tap the lit card · \(roundLength)s",
                                           icon: "lightbulb.max.fill",
                                           color: .cyan,
                                           best: lightItUpBest)
                            }
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                    .padding(24)
                    .frame(maxWidth: isLandscape ? 720 : 480)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
        .tint(.white)
    }
}

// MARK: - Mode button

/// One big rounded button on the Home screen.
struct ModeButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    let best: Int

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 60, height: 60)
                .background(color.gradient, in: RoundedRectangle(cornerRadius: 16, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.title2.weight(.bold))
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.6))
                Label("Best \(best)", systemImage: "trophy.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.6))
            }
            .foregroundStyle(.white)

            Spacer(minLength: 0)

            Image(systemName: "chevron.right")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.4))
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        )
        .contentShape(Rectangle())
    }
}

// MARK: - Shared background

/// Same dark purple gradient as Tap Frenzy, so every screen matches.
struct AppBackground: View {
    var body: some View {
        LinearGradient(
            colors: [Color(red: 0.10, green: 0.09, blue: 0.20),
                     Color(red: 0.20, green: 0.10, blue: 0.32)],
            startPoint: .top, endPoint: .bottom
        )
        .ignoresSafeArea()
    }
}

#Preview {
    HomeView()
}
