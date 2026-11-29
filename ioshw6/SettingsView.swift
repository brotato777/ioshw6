import SwiftUI

/// 設定頁
struct SettingsView: View {
    @Environment(GameSettings.self) private var settings
    @Environment(ScoreBoard.self) private var board
    @Environment(\.dismiss) private var dismiss
    @State private var confirmClear = false

    var body: some View {
        @Bindable var settings = settings

        NavigationStack {
            Form {
                Section("遊戲時間") {
                    Picker("遊戲時間", selection: $settings.duration) {
                        ForEach(GameSettings.durations, id: \.self) { seconds in
                            Text("\(seconds) 秒").tag(seconds)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    Picker("難度", selection: $settings.difficulty) {
                        ForEach(GameSettings.Difficulty.allCases) { difficulty in
                            Text(difficulty.title).tag(difficulty)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("難度")
                } footer: {
                    Text("\(settings.difficulty.foodCount) 種食物" + (settings.difficulty.shuffles ? "，位置會打亂" : ""))
                }

                Section("聲音") {
                    Toggle("背景音樂", isOn: $settings.musicEnabled)
                    Toggle("音效", isOn: $settings.effectsEnabled)
                }

                Section {
                    Button("清除排行榜", role: .destructive) {
                        confirmClear = true
                    }
                    .disabled(board.records.isEmpty)
                }
            }
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成", systemImage: "checkmark") { dismiss() }
                }
            }
            .confirmationDialog("確定要清除所有紀錄嗎？", isPresented: $confirmClear, titleVisibility: .visible) {
                Button("清除", role: .destructive) { board.clear() }
            }
        }
        .tint(Color.candy)
    }
}

#Preview {
    SettingsView()
        .environment(GameSettings())
        .environment(ScoreBoard())
}
