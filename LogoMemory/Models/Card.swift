import Foundation

/// 卡片正面顯示的內容：logo 或公司名稱
enum CardFace {
    case logo
    case name
}

struct Card: Identifiable, Equatable {
    let id = UUID()
    let company: Company
    let face: CardFace
    var isFaceUp = false
    var isMatched = false
}
