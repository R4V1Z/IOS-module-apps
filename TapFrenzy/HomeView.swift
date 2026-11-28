import SwiftUI

struct HomeView: View {

    @AppStorage("highScore") private var tapFrenzyBest = 0
    @AppStorage("lightItUpHighScore") private var lightItUpBest = 0
    @AppStorage("roundLength") private var roundLength = 60

    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                VStack(spacing: 30) {
                    Text("Tap Games")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.white)

                    Text("Pick a game")
                        .foregroundColor(.white)

                    HStack(spacing: 16) {
                        // Tap Frenzy
                        NavigationLink {
                            ContentView()
                        } label: {
                            VStack(spacing: 10) {
                                Image(systemName: "hand.tap.fill")
                                    .font(.largeTitle)
                                Text("Tap Frenzy")
                                    .font(.headline)
                                Text("Best: \(tapFrenzyBest)")
                                    .font(.subheadline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, minHeight: 160)
                            .background(Color.pink)
                            .cornerRadius(16)
                        }

                        // Light It Up
                        NavigationLink {
                            LightItUpView()
                        } label: {
                            VStack(spacing: 10) {
                                Image(systemName: "lightbulb.fill")
                                    .font(.largeTitle)
                                Text("Light It Up")
                                    .font(.headline)
                                Text("\(roundLength) seconds")
                                    .font(.subheadline)
                                Text("Best: \(lightItUpBest)")
                                    .font(.subheadline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, minHeight: 160)
                            .background(Color.blue)
                            .cornerRadius(16)
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
        .tint(.white)
    }
}

// Background used on every screen
struct AppBackground: View {
    var body: some View {
        Color(red: 0.1, green: 0.1, blue: 0.5)
            .ignoresSafeArea()
    }
}

#Preview {
    HomeView()
}
