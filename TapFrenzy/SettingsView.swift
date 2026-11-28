import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("roundLength") private var roundLength = 60

    let options = [30, 60, 90]

    var body: some View {
        NavigationStack {
            Form {
                Section("Light It Up · Round length") {
                    Picker("Round length", selection: $roundLength) {
                        ForEach(options, id: \.self) { seconds in
                            Text("\(seconds)s").tag(seconds)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text("The level goes up every quarter of the round.")
                        .font(.footnote)
                        .foregroundColor(.gray)
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    SettingsView()
}
