import SwiftUI

struct CardView: View {
    let card: Card
    var isShaking = false

    var body: some View {
        FlipView(angle: card.isFaceUp ? 0 : 180) {
            CardFront(card: card)
        } back: {
            CardBack()
        }
        .animation(.easeInOut(duration: 0.35), value: card.isFaceUp)
        // 配對成功：銅色外框發光
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .strokeBorder(Theme.copper, lineWidth: 3)
                .opacity(card.isMatched ? 1 : 0)
        }
        .shadow(color: Theme.copper.opacity(card.isMatched ? 0.7 : 0), radius: card.isMatched ? 10 : 0)
        .scaleEffect(card.isMatched ? 0.94 : 1)
        .animation(.spring(response: 0.35, dampingFraction: 0.45), value: card.isMatched)
        .modifier(ShakeEffect(progress: isShaking ? 1 : 0))
        .animation(.linear(duration: 0.4), value: isShaking)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        guard card.isFaceUp else { return "蓋著的卡片" }
        switch card.face {
        case .logo: return "\(card.company.name) 的 logo"
        case .name: return card.company.name
        }
    }
}

/// 翻牌動畫：角度 0 顯示正面、180 顯示背面，轉到 90 度時切換內容
struct FlipView<Front: View, Back: View>: View, Animatable {
    var angle: Double
    let front: Front
    let back: Back

    init(angle: Double, @ViewBuilder front: () -> Front, @ViewBuilder back: () -> Back) {
        self.angle = angle
        self.front = front()
        self.back = back()
    }

    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }

    var body: some View {
        ZStack {
            front
                .opacity(angle < 90 ? 1 : 0)
            back
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                .opacity(angle < 90 ? 0 : 1)
        }
        .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.4)
    }
}

/// 翻錯時左右抖動
struct ShakeEffect: GeometryEffect {
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        let offset = sin(progress * .pi * 6) * 7
        return ProjectionTransform(CGAffineTransform(translationX: offset, y: 0))
    }
}

/// 卡片正面：絲印白底，上方一條品牌色細線
struct CardFront: View {
    let card: Card

    var body: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Theme.silk)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(card.company.brandColor)
                    .frame(height: 4)
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay {
                content
                    .padding(8)
            }
            .shadow(color: .black.opacity(0.3), radius: 3, y: 2)
    }

    @ViewBuilder
    private var content: some View {
        switch card.face {
        case .logo:
            LogoImage(company: card.company)
                .padding(6)
        case .name:
            VStack(spacing: 4) {
                Text(card.company.name)
                    .font(.system(.headline).weight(.heavy))
                    .foregroundStyle(Color(hex: 0x1A1A16))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(card.company.hint)
                    .font(.caption2)
                    .foregroundStyle(Color(hex: 0x5C5B52))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.6)
            }
        }
    }
}

/// 顯示公司 logo；Assets 裡沒有圖時用品牌色圓形 + 縮寫代替
struct LogoImage: View {
    let company: Company

    var body: some View {
        if company.hasLogoImage {
            Image(company.id)
                .resizable()
                .scaledToFit()
        } else {
            GeometryReader { proxy in
                let side = min(proxy.size.width, proxy.size.height)
                Circle()
                    .fill(company.brandColor)
                    .frame(width: side, height: side)
                    .overlay {
                        Text(company.initials)
                            .font(.system(size: side * 0.36, weight: .black))
                            .foregroundStyle(.white)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

/// 卡片背面：一顆晶片，上下兩排銅腳，中間是晶粒
struct CardBack: View {
    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Theme.chip)
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(Theme.copper.opacity(0.55), lineWidth: 2)

                VStack {
                    ChipPins(count: 5, pinWidth: max(2, w * 0.05), height: max(3, w * 0.06))
                    Spacer()
                    ChipPins(count: 5, pinWidth: max(2, w * 0.05), height: max(3, w * 0.06))
                }
                .padding(.vertical, w * 0.09)

                RoundedRectangle(cornerRadius: 4)
                    .strokeBorder(Theme.copper, lineWidth: 2)
                    .frame(width: w * 0.46, height: w * 0.36)
                    .overlay {
                        Circle()
                            .fill(Theme.copper.opacity(0.8))
                            .frame(width: w * 0.07)
                            .padding(w * 0.04)
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    }
            }
        }
        .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
    }
}

#Preview {
    HStack {
        CardView(card: Card(company: Company.all[0], face: .logo, isFaceUp: true))
        CardView(card: Card(company: Company.all[0], face: .name, isFaceUp: true, isMatched: true))
        CardView(card: Card(company: Company.all[1], face: .logo))
    }
    .frame(height: 140)
    .padding()
    .background(Theme.board)
}
