import SwiftUI

struct HomeView: View {
    @Environment(GameModel.self) private var game
    @Environment(SettingsModel.self) private var settings
    @Environment(LeaderboardStore.self) private var leaderboard

    @State private var isPlaying = false
    @State private var activeSheet: HomeSheet?
    @State private var chipGlow = false

    enum HomeSheet: String, Identifiable {
        case tutorial, settings, leaderboard
        var id: String { rawValue }
    }

    var body: some View {
        ZStack {
            CircuitBackground()

            VStack(spacing: 0) {
                Spacer()

                TitleChip(glow: chipGlow)

                Text("把科技公司的 logo 和名字配成一對")
                    .font(.headline)
                    .foregroundStyle(Theme.silk.opacity(0.85))
                    .padding(.top, 30)

                Text("題庫 \(Company.all.count) 家公司")
                    .font(Theme.mono(.caption, weight: .medium))
                    .foregroundStyle(Theme.copper)
                    .padding(.top, 6)

                Spacer()

                VStack(spacing: 14) {
                    if let best = leaderboard.best(for: settings.difficulty) {
                        Label("\(settings.difficulty.title)最高分 \(best.score)（\(best.name)）", systemImage: "crown.fill")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Theme.copper)
                    }

                    Button(action: startGame) {
                        Label("開始遊戲", systemImage: "play.fill")
                    }
                    .buttonStyle(CopperButtonStyle())

                    Text("難度：\(settings.difficulty.title)（\(settings.difficulty.summary)）")
                        .font(.footnote)
                        .foregroundStyle(Theme.silk.opacity(0.8))

                    HStack(spacing: 10) {
                        Button { activeSheet = .tutorial } label: { Label("教學", systemImage: "book.fill") }
                        Button { activeSheet = .leaderboard } label: { Label("排行榜", systemImage: "trophy.fill") }
                        Button { activeSheet = .settings } label: { Label("設定", systemImage: "gearshape.fill") }
                    }
                    .buttonStyle(CopperOutlineButtonStyle())
                    .labelStyle(.titleOnly)
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 24)
            }
        }
        .fullScreenCover(isPresented: $isPlaying) {
            GameView()
                .gameEnvironment(game, settings, leaderboard)
        }
        .sheet(item: $activeSheet) { sheet in
            Group {
                switch sheet {
                case .tutorial:
                    TutorialView()
                case .settings:
                    SettingsView()
                case .leaderboard:
                    LeaderboardView()
                }
            }
            .gameEnvironment(game, settings, leaderboard)
        }
        .task {
            settings.applyAudio()
            chipGlow = true
            if !settings.hasSeenTutorial {
                activeSheet = .tutorial
            }
        }
    }

    private func startGame() {
        game.start(difficulty: settings.difficulty, penaltyEnabled: settings.mismatchPenalty)
        isPlaying = true
    }
}

/// 首頁標題：做成一顆晶片，上下有銅腳，外框會微微發光
private struct TitleChip: View {
    let glow: Bool

    var body: some View {
        VStack(spacing: 6) {
            Text("科技翻翻樂")
                .font(.system(size: 40, weight: .black))
                .foregroundStyle(Theme.silk)
                .tracking(2)
            Text("LOGO-MATCH · v1.0")
                .font(Theme.mono(.footnote, weight: .medium))
                .foregroundStyle(Theme.copper)
                .tracking(3)
        }
        .padding(.vertical, 26)
        .frame(width: 250)
        .background(Theme.chip, in: RoundedRectangle(cornerRadius: 10))
        .overlay(alignment: .top) { ChipPins().offset(y: -10) }
        .overlay(alignment: .bottom) { ChipPins().offset(y: 10) }
        .shadow(color: Theme.copper.opacity(glow ? 0.45 : 0.1), radius: glow ? 18 : 6)
        .shadow(color: .black.opacity(0.3), radius: 0, y: 10)
        .animation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true), value: glow)
    }
}

/// 晶片的一排銅腳
struct ChipPins: View {
    var count = 10
    var pinWidth: CGFloat = 8
    var height: CGFloat = 10

    var body: some View {
        HStack(spacing: pinWidth * 1.2) {
            ForEach(0..<count, id: \.self) { _ in
                Rectangle()
                    .fill(Theme.copper)
                    .frame(width: pinWidth, height: height)
            }
        }
    }
}

#Preview {
    HomeView()
        .environment(GameModel())
        .environment(SettingsModel())
        .environment(LeaderboardStore())
        .preferredColorScheme(.dark)
}
