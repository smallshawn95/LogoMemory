import SwiftUI

struct TutorialView: View {
    @Environment(SettingsModel.self) private var settings
    @Environment(\.dismiss) private var dismiss

    /// 從首頁以 sheet 開啟時顯示「開始玩」按鈕；從設定頁推進來時不需要
    var showsCloseButton = true

    @State private var page = 0

    private let pages: [TutorialPage] = [
        TutorialPage(systemImage: "hand.tap.fill", color: Theme.copper,
                     title: "翻開兩張卡",
                     text: "每次翻開兩張卡片。卡片有兩種：一種是公司的 logo，另一種是公司名稱。"),
        TutorialPage(systemImage: "link", color: Theme.copper,
                     title: "logo ↔ 名稱 配成一對",
                     text: "logo 和它對應的公司名稱就是一對，配對成功的卡片會保持翻開。",
                     showsDemo: true),
        TutorialPage(systemImage: "timer", color: Color(hex: 0xFF9F1C),
                     title: "在時間內全部配完",
                     text: "畫面上方有倒數計時。翻錯會蓋回去，如果開啟「翻錯扣秒」還會扣掉 3 秒！"),
        TutorialPage(systemImage: "flame.fill", color: Color(hex: 0xFF4D3D),
                     title: "Combo 拿高分",
                     text: "每組 100 分，連續配對成功有 Combo 加成；過關時剩下的每一秒再加 10 分。"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $page) {
                ForEach(pages.indices, id: \.self) { index in
                    TutorialPageView(page: pages[index])
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            if showsCloseButton {
                Button {
                    if page < pages.count - 1 {
                        withAnimation { page += 1 }
                    } else {
                        settings.hasSeenTutorial = true
                        dismiss()
                    }
                } label: {
                    Text(page < pages.count - 1 ? "下一步" : "開始玩！")
                }
                .buttonStyle(CopperButtonStyle())
                .padding(24)
            }
        }
        .background(Theme.boardDark.ignoresSafeArea())
        .navigationTitle("遊戲教學")
        .onDisappear {
            settings.hasSeenTutorial = true
        }
    }
}

private struct TutorialPage {
    let systemImage: String
    let color: Color
    let title: String
    let text: String
    var showsDemo = false
}

private struct TutorialPageView: View {
    let page: TutorialPage

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            if page.showsDemo {
                FlipDemo()
            } else {
                Image(systemName: page.systemImage)
                    .font(.system(size: 64))
                    .foregroundStyle(page.color)
                    .frame(width: 130, height: 130)
                    .background(Theme.chip, in: RoundedRectangle(cornerRadius: 12))
                    .overlay(alignment: .top) { ChipPins(count: 6).offset(y: -10) }
                    .overlay(alignment: .bottom) { ChipPins(count: 6).offset(y: 10) }
                    .frame(height: 170)
            }
            Text(page.title)
                .font(.title.weight(.black))
                .foregroundStyle(Theme.silk)
                .multilineTextAlignment(.center)
            Text(page.text)
                .font(.body)
                .foregroundStyle(Theme.silk.opacity(0.75))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer()
            Spacer()
        }
    }
}

/// 教學頁的小示範：兩張卡自動翻開又蓋回
private struct FlipDemo: View {
    @State private var isFaceUp = false
    private let company = Company.all[0]

    var body: some View {
        HStack(spacing: 16) {
            CardView(card: Card(company: company, face: .logo, isFaceUp: isFaceUp, isMatched: isFaceUp))
            Image(systemName: "arrow.left.and.right")
                .font(.title2.bold())
                .foregroundStyle(.secondary)
            CardView(card: Card(company: company, face: .name, isFaceUp: isFaceUp, isMatched: isFaceUp))
        }
        .frame(height: 150)
        .padding(.horizontal, 40)
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1.5))
                isFaceUp.toggle()
            }
        }
    }
}

#Preview {
    TutorialView()
        .environment(SettingsModel())
}
