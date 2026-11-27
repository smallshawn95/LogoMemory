import SwiftUI

@main
struct LogoMemoryApp: App {
    // 三個 @Observable 物件在 App 層建立一次，透過 environment 傳給所有畫面
    @State private var game = GameModel()
    @State private var settings = SettingsModel()
    @State private var leaderboard = LeaderboardStore()

    var body: some Scene {
        WindowGroup {
            HomeView()
                .gameEnvironment(game, settings, leaderboard)
        }
    }
}

extension View {
    /// 注入同一組 environment 物件，並套用電路板風格（深色模式 + 銅色強調色）。
    /// sheet / fullScreenCover 裡也呼叫一次，確保拿得到同樣的物件與外觀。
    func gameEnvironment(_ game: GameModel, _ settings: SettingsModel, _ leaderboard: LeaderboardStore) -> some View {
        self
            .environment(game)
            .environment(settings)
            .environment(leaderboard)
            .tint(Theme.copper)
            .preferredColorScheme(.dark)
    }
}
