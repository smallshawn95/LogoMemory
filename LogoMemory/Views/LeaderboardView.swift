import SwiftUI

struct LeaderboardView: View {
    @Environment(LeaderboardStore.self) private var leaderboard
    @Environment(SettingsModel.self) private var settings
    @Environment(\.dismiss) private var dismiss

    @State private var difficulty: Difficulty = .normal

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("難度", selection: $difficulty) {
                    ForEach(Difficulty.allCases) { level in
                        Text(level.title).tag(level)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                let entries = leaderboard.top(for: difficulty)
                if entries.isEmpty {
                    ContentUnavailableView(
                        "還沒有紀錄",
                        systemImage: "trophy",
                        description: Text("在「\(difficulty.title)」難度過關，就能把名字留在這裡！")
                    )
                } else {
                    List {
                        ForEach(Array(entries.enumerated()), id: \.element.id) { index, entry in
                            LeaderboardRow(rank: index + 1, entry: entry)
                                .listRowBackground(Theme.chip)
                                .listRowSeparatorTint(Theme.copper.opacity(0.25))
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Theme.boardDark.ignoresSafeArea())
            .navigationTitle("排行榜")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
            .onAppear { difficulty = settings.difficulty }
        }
    }
}

private struct LeaderboardRow: View {
    let rank: Int
    let entry: ScoreEntry

    private var medal: String? {
        switch rank {
        case 1: "🥇"
        case 2: "🥈"
        case 3: "🥉"
        default: nil
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            Group {
                if let medal {
                    Text(medal).font(.title)
                } else {
                    Text("\(rank)")
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 40)

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.name)
                    .font(.headline)
                Text("\(entry.timeUsed) 秒・\(entry.moves) 步・\(entry.date.formatted(date: .numeric, time: .omitted))")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(entry.score)")
                .font(Theme.mono(.title3))
                .foregroundStyle(Theme.copper)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    LeaderboardView()
        .environment(LeaderboardStore())
        .environment(SettingsModel())
}
