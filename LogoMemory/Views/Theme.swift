import SwiftUI

/// 電路板風格的顏色與字型
enum Theme {
    /// 電路板綠
    static let board = Color(hex: 0x0F3D2E)
    /// 電路板深綠（sheet 背景）
    static let boardDark = Color(hex: 0x0A2C21)
    /// 銅箔金
    static let copper = Color(hex: 0xD9A441)
    /// 銅箔陰影
    static let copperDark = Color(hex: 0x8E6A26)
    /// 絲印白（文字、卡片正面）
    static let silk = Color(hex: 0xF3F1E6)
    /// 晶片黑
    static let chip = Color(hex: 0x141614)

    /// 等寬數字字型（iOS 內建 SF Mono）
    static func mono(_ style: Font.TextStyle, weight: Font.Weight = .bold) -> Font {
        .system(style, design: .monospaced).weight(weight)
    }
}

/// 電路板背景：用 Canvas 畫走線與焊點，TimelineView 讓電流光點沿著走線移動
struct CircuitBackground: View {
    /// 遊戲畫面時關掉動畫，避免干擾
    var animated = true

    private let spacing: CGFloat = 64

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !animated)) { context in
            Canvas { ctx, size in
                drawBoard(in: ctx, size: size)
                if animated {
                    drawPulses(in: ctx, size: size, time: context.date.timeIntervalSinceReferenceDate)
                }
            }
        }
        .background(Theme.board)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private func hash(_ a: Int, _ b: Int) -> Int {
        (((a &* 73_856_093) ^ (b &* 19_349_663)) & 0x7FFF_FFFF) % 100
    }

    private func drawBoard(in ctx: GraphicsContext, size: CGSize) {
        let cols = Int(size.width / spacing) + 2
        let rows = Int(size.height / spacing) + 2
        let traceColor = Theme.copper.opacity(0.16)

        // 走線：每個焊點往右、往下隨機連線
        var traces = Path()
        for i in 0..<cols {
            for j in 0..<rows {
                let p = CGPoint(x: CGFloat(i) * spacing, y: CGFloat(j) * spacing)
                if hash(i, j) < 55 {
                    traces.move(to: p)
                    traces.addLine(to: CGPoint(x: p.x + spacing, y: p.y))
                }
                if hash(j, i) < 40 {
                    traces.move(to: p)
                    traces.addLine(to: CGPoint(x: p.x, y: p.y + spacing))
                }
            }
        }
        ctx.stroke(traces, with: .color(traceColor), lineWidth: 2)

        // 焊點
        for i in 0..<cols {
            for j in 0..<rows {
                let center = CGPoint(x: CGFloat(i) * spacing, y: CGFloat(j) * spacing)
                let isBig = hash(i &+ 7, j &+ 3) < 15
                let r: CGFloat = isBig ? 6 : 3.5
                let rect = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
                if isBig {
                    ctx.stroke(Path(ellipseIn: rect), with: .color(Theme.copper.opacity(0.35)), lineWidth: 2)
                } else {
                    ctx.fill(Path(ellipseIn: rect), with: .color(Theme.copper.opacity(0.3)))
                }
            }
        }
    }

    /// 沿著幾條水平走線移動的光點
    private func drawPulses(in ctx: GraphicsContext, size: CGSize, time: Double) {
        let rows = Int(size.height / spacing) + 1
        for j in stride(from: 1, to: rows, by: 3) {
            let y = CGFloat(j) * spacing
            let speed = 50 + Double(j % 4) * 18
            let travel = Double(size.width + 120)
            let x = CGFloat((time * speed + Double(j) * 137).truncatingRemainder(dividingBy: travel)) - 60
            for k in 0..<4 {
                let px = x - CGFloat(k) * 9
                let r: CGFloat = k == 0 ? 4 : 3
                let opacity = k == 0 ? 0.95 : 0.5 - Double(k) * 0.12
                ctx.fill(Path(ellipseIn: CGRect(x: px - r, y: y - r, width: r * 2, height: r * 2)),
                         with: .color(Theme.copper.opacity(opacity)))
            }
            ctx.fill(Path(ellipseIn: CGRect(x: x - 11, y: y - 11, width: 22, height: 22)),
                     with: .color(Theme.copper.opacity(0.18)))
        }
    }
}

/// 銅色焊盤按鈕（主要動作）
struct CopperButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title2.weight(.black))
            .foregroundStyle(Color(hex: 0x1A1406))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Theme.copper, in: RoundedRectangle(cornerRadius: 6))
            .background(Theme.copperDark, in: RoundedRectangle(cornerRadius: 6).offset(y: configuration.isPressed ? 1 : 5))
            .offset(y: configuration.isPressed ? 4 : 0)
            .animation(.easeOut(duration: 0.08), value: configuration.isPressed)
    }
}

/// 銅框按鈕（次要動作）
struct CopperOutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.mono(.subheadline))
            .foregroundStyle(Theme.copper)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Theme.chip.opacity(configuration.isPressed ? 0.9 : 0.55), in: RoundedRectangle(cornerRadius: 6))
            .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Theme.copper, lineWidth: 2))
    }
}
