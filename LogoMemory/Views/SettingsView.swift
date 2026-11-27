import SwiftUI

struct SettingsView: View {
    @Environment(SettingsModel.self) private var settings
    @Environment(LeaderboardStore.self) private var leaderboard
    @Environment(\.dismiss) private var dismiss

    @State private var confirmReset = false

    var body: some View {
        @Bindable var settings = settings

        NavigationStack {
            Form {
                Group {
                Section {
                    Picker("難度", selection: $settings.difficulty) {
                        ForEach(Difficulty.allCases) { level in
                            Text("\(level.title)（\(level.summary)）").tag(level)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    Text("難度")
                }

                Section {
                    Toggle(isOn: $settings.mismatchPenalty) {
                        Label("翻錯扣 \(GameModel.mismatchPenaltySeconds) 秒", systemImage: "minus.circle")
                    }
                } header: {
                    Text("規則")
                } footer: {
                    Text("開啟後每次配對錯誤會扣掉時間，比較有挑戰性。")
                }

                Section("聲音") {
                    Toggle(isOn: $settings.soundEnabled) {
                        Label("音效", systemImage: "speaker.wave.2.fill")
                    }
                    Toggle(isOn: $settings.musicEnabled) {
                        Label("背景音樂", systemImage: "music.note")
                    }
                }

                Section("玩家") {
                    TextField("玩家名稱（存排行榜時使用）", text: $settings.playerName)
                }

                Section("其他") {
                    NavigationLink {
                        TutorialView(showsCloseButton: false)
                    } label: {
                        Label("遊戲教學", systemImage: "book.fill")
                    }
                    Button(role: .destructive) {
                        confirmReset = true
                    } label: {
                        Label("清除排行榜", systemImage: "trash")
                    }
                    .disabled(leaderboard.entries.isEmpty)
                }

                Section {
                    Text("本 App 中出現的 logo 與商標均屬於各公司所有，僅作為課堂學習用途。Logo 圖片來源：Wikimedia Commons。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } header: {
                    Text("關於")
                }
                }
                .listRowBackground(Theme.chip)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.boardDark)
            .navigationTitle("設定")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
            .confirmationDialog("確定要清除所有排行榜紀錄嗎？", isPresented: $confirmReset, titleVisibility: .visible) {
                Button("清除", role: .destructive) { leaderboard.reset() }
                Button("取消", role: .cancel) {}
            }
        }
    }
}

#Preview {
    SettingsView()
        .environment(SettingsModel())
        .environment(LeaderboardStore())
}
