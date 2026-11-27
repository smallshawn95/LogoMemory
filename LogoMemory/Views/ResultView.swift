import SwiftUI

struct ResultView: View {
    @Environment(GameModel.self) private var game
    @Environment(SettingsModel.self) private var settings
    @Environment(LeaderboardStore.self) private var leaderboard

    let onReplay: () -> Void
    let onHome: () -> Void

    @State private var playerName = ""
    @State private var savedRank: Int?
    @State private var isNewRecord = false
    @State private var appeared = false
    @FocusState private var nameFocused: Bool

    private var won: Bool { game.state == .won }

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                headline
                statsGrid
                if won { saveSection }
                buttons
            }
            .padding(24)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.boardDark.ignoresSafeArea())
        .onAppear {
            playerName = settings.playerName
            if won {
                let previousBest = leaderboard.best(for: game.difficulty)?.score ?? 0
                isNewRecord = game.score > previousBest
            }
            withAnimation(.spring(response: 0.5, dampingFraction: 0.55)) {
                appeared = true
            }
        }
    }

    private var headline: some View {
        VStack(spacing: 10) {
            Image(systemName: won ? "trophy.fill" : "hourglass.bottomhalf.filled")
                .font(.system(size: 64))
                .foregroundStyle(won ? Theme.copper : Color(hex: 0xFF9F1C))
                .shadow(color: Theme.copper.opacity(won ? 0.6 : 0), radius: 16)
                .scaleEffect(appeared ? 1 : 0.3)
                .rotationEffect(.degrees(appeared ? 0 : -30))
            Text(won ? "恭喜過關！" : "時間到！")
                .font(.largeTitle.weight(.black))
                .foregroundStyle(Theme.silk)
            Text(won ? "ALL PAIRS CONNECTED" : "TIME OUT")
                .font(Theme.mono(.caption, weight: .medium))
                .foregroundStyle(Theme.copper)
                .tracking(3)
            if isNewRecord {
                Text("新紀錄！")
                    .font(.headline.weight(.black))
                    .foregroundStyle(Color(hex: 0x1A1406))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Theme.copper, in: RoundedRectangle(cornerRadius: 4))
                    .scaleEffect(appeared ? 1 : 0)
            }
            if !won {
                Text("配對了 \(game.matchedPairs) / \(game.totalPairs) 組，答案已經全部翻開，看看你錯過了哪些吧！")
                    .font(.subheadline)
                    .foregroundStyle(Theme.silk.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.top, 12)
    }

    private var statsGrid: some View {
        Grid(horizontalSpacing: 12, verticalSpacing: 12) {
            GridRow {
                ResultStat(title: "總分", value: "\(game.score)", systemImage: "star.fill")
                ResultStat(title: "難度", value: game.difficulty.title, systemImage: "speedometer")
            }
            GridRow {
                ResultStat(title: "用時", value: "\(game.elapsedSeconds) 秒", systemImage: "timer")
                ResultStat(title: "步數", value: "\(game.moves)", systemImage: "hand.tap.fill")
            }
            GridRow {
                ResultStat(title: "最高 Combo", value: "x\(game.bestCombo)", systemImage: "flame.fill")
                ResultStat(title: "時間獎勵", value: "+\(game.timeBonus)", systemImage: "clock.badge.checkmark")
            }
        }
    }

    @ViewBuilder
    private var saveSection: some View {
        if let rank = savedRank {
            Label("已登上排行榜，第 \(rank) 名！", systemImage: "checkmark.seal.fill")
                .font(.headline)
                .foregroundStyle(Theme.copper)
        } else {
            VStack(spacing: 10) {
                TextField("輸入你的名字", text: $playerName)
                    .padding(12)
                    .foregroundStyle(Theme.silk)
                    .background(Theme.chip, in: RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Theme.copper.opacity(0.5), lineWidth: 1))
                    .focused($nameFocused)
                    .submitLabel(.done)
                    .onSubmit(save)
                Button(action: save) {
                    Label("儲存到排行榜", systemImage: "square.and.arrow.down.fill")
                }
                .buttonStyle(CopperOutlineButtonStyle())
            }
        }
    }

    private var buttons: some View {
        VStack(spacing: 12) {
            Button(action: onReplay) {
                Label("再玩一次", systemImage: "arrow.counterclockwise")
            }
            .buttonStyle(CopperButtonStyle())

            Button(action: onHome) {
                Label("回到首頁", systemImage: "house.fill")
            }
            .buttonStyle(CopperOutlineButtonStyle())
        }
        .padding(.top, 6)
    }

    private func save() {
        let trimmed = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        let name = trimmed.isEmpty ? "玩家" : trimmed
        settings.playerName = name
        let entry = ScoreEntry(
            name: name,
            score: game.score,
            timeUsed: game.elapsedSeconds,
            moves: game.moves,
            difficulty: game.difficulty,
            date: .now
        )
        nameFocused = false
        withAnimation {
            savedRank = leaderboard.add(entry)
        }
    }
}

private struct ResultStat: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 4) {
            Label(title, systemImage: systemImage)
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.silk.opacity(0.7))
            Text(value)
                .font(Theme.mono(.title2))
                .foregroundStyle(Theme.copper)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Theme.chip, in: RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(Theme.copper.opacity(0.35), lineWidth: 1))
    }
}
