import SwiftUI

struct GameView: View {
    @Environment(GameModel.self) private var game
    @Environment(SettingsModel.self) private var settings
    @Environment(LeaderboardStore.self) private var leaderboard
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    @State private var showResult = false

    var body: some View {
        VStack(spacing: 14) {
            header
            TimeBar(remaining: game.timeRemaining, progress: game.timeProgress)
            GeometryReader { proxy in
                cardGrid(in: proxy.size)
            }
        }
        .padding()
        .background(CircuitBackground(animated: false))
        .overlay(alignment: .top) {
            floatingMessage
        }
        .overlay {
            if game.state == .paused {
                PauseOverlay(
                    onResume: { game.resume() },
                    onRestart: { game.replay() },
                    onQuit: quit
                )
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: game.state)
        .sheet(isPresented: $showResult) {
            ResultView(
                onReplay: {
                    showResult = false
                    game.replay()
                },
                onHome: {
                    showResult = false
                    quit()
                }
            )
            .gameEnvironment(game, settings, leaderboard)
            .interactiveDismissDisabled()
        }
        .onChange(of: game.state) { _, newState in
            guard newState == .won || newState == .lost else { return }
            // 停一下讓玩家看到最後的翻牌 / 答案，再跳出結算畫面
            Task {
                try? await Task.sleep(for: .milliseconds(newState == .won ? 700 : 1500))
                if game.isFinished { showResult = true }
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase != .active { game.pause() }
        }
    }

    // MARK: - 上方資訊列

    private var header: some View {
        HStack(alignment: .center, spacing: 12) {
            Button {
                game.pause()
            } label: {
                Image(systemName: "pause.fill")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.copper)
                    .frame(width: 38, height: 38)
                    .background(Theme.chip, in: RoundedRectangle(cornerRadius: 6))
                    .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Theme.copper, lineWidth: 2))
            }
            .accessibilityLabel("暫停")
            .disabled(game.state != .playing)

            Spacer()

            StatBadge(title: "分數", value: "\(game.score)")
                .contentTransition(.numericText())
                .animation(.snappy, value: game.score)
            StatBadge(title: "步數", value: "\(game.moves)")
            StatBadge(title: "配對", value: "\(game.matchedPairs)/\(game.totalPairs)")
        }
    }

    // MARK: - 卡片格子

    private func cardGrid(in size: CGSize) -> some View {
        let columns = game.difficulty.columns
        let rows = max(1, Int((Double(game.cards.count) / Double(columns)).rounded(.up)))
        let spacing: CGFloat = 10
        let aspect: CGFloat = 0.75   // 寬 : 高

        // 依可用空間算出最大的卡片尺寸，讓所有卡片一次放得下
        let widthFit = (size.width - spacing * CGFloat(columns - 1)) / CGFloat(columns)
        let heightFit = (size.height - spacing * CGFloat(rows - 1)) / CGFloat(rows) * aspect
        let cardWidth = max(10, min(widthFit, heightFit))
        let cardHeight = cardWidth / aspect

        let gridItems = Array(repeating: GridItem(.fixed(cardWidth), spacing: spacing), count: columns)

        return LazyVGrid(columns: gridItems, spacing: spacing) {
            ForEach(game.cards) { card in
                CardView(card: card, isShaking: game.shakingCardIDs.contains(card.id))
                    .frame(width: cardWidth, height: cardHeight)
                    .contentShape(Rectangle())
                    .onTapGesture { game.flip(card) }
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.spring(response: 0.45, dampingFraction: 0.8), value: game.cards.map(\.id))
    }

    // MARK: - 飄出的提示（+分數 / -秒數）

    @ViewBuilder
    private var floatingMessage: some View {
        if let message = game.floatingMessage {
            FloatingMessageView(message: message)
                .id(message.id)
        }
    }

    private func quit() {
        game.quit()
        dismiss()
    }
}

// MARK: - 子元件

/// 晶片樣式的數值顯示
private struct StatBadge: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Theme.silk.opacity(0.7))
            Text(value)
                .font(Theme.mono(.title3))
                .foregroundStyle(Theme.copper)
        }
        .frame(minWidth: 64)
        .padding(.vertical, 5)
        .padding(.horizontal, 8)
        .background(Theme.chip, in: RoundedRectangle(cornerRadius: 6))
        .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Theme.copper.opacity(0.5), lineWidth: 1))
    }
}

/// 倒數條：一格一格的銅條，剩 50% 變橘、剩 10 秒變紅
private struct TimeBar: View {
    let remaining: Int
    let progress: Double

    private var color: Color {
        if remaining <= 10 { return Color(hex: 0xFF4D3D) }
        if progress < 0.5 { return Color(hex: 0xFF9F1C) }
        return Theme.copper
    }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "bolt.fill")
                .foregroundStyle(color)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2).fill(Theme.chip)
                    SegmentedFill(color: color)
                        .frame(width: proxy.size.width * max(0, min(1, progress)))
                        .animation(.linear(duration: 0.9), value: progress)
                }
            }
            .frame(height: 12)
            Text("\(remaining) 秒")
                .font(Theme.mono(.subheadline))
                .foregroundStyle(color)
                .frame(width: 64, alignment: .trailing)
                .scaleEffect(remaining <= 10 && remaining > 0 ? 1.12 : 1)
                .animation(.spring(response: 0.25, dampingFraction: 0.4), value: remaining)
        }
    }
}

private struct SegmentedFill: View {
    let color: Color

    var body: some View {
        Canvas { ctx, size in
            var x: CGFloat = 0
            while x < size.width {
                let w = min(10, size.width - x)
                ctx.fill(Path(CGRect(x: x, y: 0, width: w, height: size.height)), with: .color(color))
                x += 13
            }
        }
    }
}

/// 出現後往上飄並淡出
private struct FloatingMessageView: View {
    let message: FloatingMessage
    @State private var animate = false

    var body: some View {
        Text(message.text)
            .font(Theme.mono(.title2))
            .foregroundStyle(message.isPositive ? Theme.copper : Color(hex: 0xFF4D3D))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Theme.chip, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(message.isPositive ? Theme.copper : Color(hex: 0xFF4D3D), lineWidth: 2))
            .shadow(color: .black.opacity(0.3), radius: 6, y: 3)
            .offset(y: animate ? 60 : 110)
            .opacity(animate ? 0 : 1)
            .scaleEffect(animate ? 1.1 : 0.8)
            .allowsHitTesting(false)
            .onAppear {
                withAnimation(.easeOut(duration: 1.1)) {
                    animate = true
                }
            }
    }
}

private struct PauseOverlay: View {
    let onResume: () -> Void
    let onRestart: () -> Void
    let onQuit: () -> Void

    var body: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            VStack(spacing: 16) {
                Text("暫停中")
                    .font(.largeTitle.weight(.black))
                    .foregroundStyle(Theme.silk)
                Text("SYSTEM PAUSED")
                    .font(Theme.mono(.caption, weight: .medium))
                    .foregroundStyle(Theme.copper)
                    .tracking(3)
                    .padding(.top, -10)
                Button(action: onResume) {
                    Label("繼續遊戲", systemImage: "play.fill")
                }
                .buttonStyle(CopperButtonStyle())
                Button(action: onRestart) {
                    Label("重新開始", systemImage: "arrow.counterclockwise")
                }
                .buttonStyle(CopperOutlineButtonStyle())
                Button(action: onQuit) {
                    Label("回到首頁", systemImage: "house.fill")
                }
                .buttonStyle(CopperOutlineButtonStyle())
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 28)
            .frame(maxWidth: 320)
            .background(Theme.boardDark, in: RoundedRectangle(cornerRadius: 12))
            .overlay(alignment: .top) { ChipPins(count: 8).offset(y: -10) }
            .overlay(alignment: .bottom) { ChipPins(count: 8).offset(y: 10) }
            .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.copper.opacity(0.6), lineWidth: 1.5))
        }
    }
}

#Preview {
    let game = GameModel()
    game.start(difficulty: .normal, penaltyEnabled: true)
    return GameView()
        .environment(game)
        .environment(SettingsModel())
        .environment(LeaderboardStore())
        .preferredColorScheme(.dark)
}
