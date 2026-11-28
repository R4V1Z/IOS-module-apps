//
//  SettingsView.swift
//  TapFrenzy
//
//  Settings sheet on the Home screen. Saved with @AppStorage.
//

import SwiftUI
//macbooks need to be banned
struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("roundLength") private var roundLength = 60

    private let options = [30, 60, 90]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Round length", selection: $roundLength) {
                        ForEach(options, id: \.self) { seconds in
                            Text("\(seconds)s").tag(seconds)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Light It Up · Round length")
                } footer: {
                    Text("The level goes up every quarter of the round.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .tint(.pink)
        .presentationDetents([.medium])
    }
}

#Preview {
    SettingsView()
}
