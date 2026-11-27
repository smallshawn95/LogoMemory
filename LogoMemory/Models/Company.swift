import SwiftUI

/// 一間科技公司。`id` 同時也是 Assets 裡 logo 圖片的名稱（例如 "apple"）。
struct Company: Identifiable, Hashable {
    let id: String
    let name: String
    /// 顯示在「名稱卡」上的提示，例如代表產品
    let hint: String
    /// 品牌主色，用在卡片邊框與沒有 logo 圖時的備用圖示
    let brandHex: UInt32

    var brandColor: Color { Color(hex: brandHex) }

    /// Assets 裡有沒有這間公司的 logo 圖
    var hasLogoImage: Bool { UIImage(named: id) != nil }

    /// 沒有 logo 圖時，備用圖示顯示的縮寫
    var initials: String { String(name.prefix(2)) }
}

extension Company {
    /// 題庫：簡單 6 組、普通 8 組、困難 10 組，每局從這裡隨機抽（至少要有 10 家）
    /// 新增公司時，把同名的 logo PNG 放進 Assets.xcassets/Logos 即可
    static let all: [Company] = [
        Company(id: "apple", name: "Apple", hint: "iPhone・Mac", brandHex: 0x111111),
        Company(id: "google", name: "Google", hint: "搜尋・Android", brandHex: 0x4285F4),
        Company(id: "microsoft", name: "Microsoft", hint: "Windows・Office", brandHex: 0x00A4EF),
        Company(id: "meta", name: "Meta", hint: "Facebook・Instagram", brandHex: 0x0668E1),
        Company(id: "amazon", name: "Amazon", hint: "網路購物・AWS", brandHex: 0xFF9900),
        Company(id: "netflix", name: "Netflix", hint: "影音串流", brandHex: 0xE50914),
        Company(id: "tesla", name: "Tesla", hint: "電動車", brandHex: 0xCC0000),
        Company(id: "spotify", name: "Spotify", hint: "音樂串流", brandHex: 0x1DB954),
        Company(id: "openai", name: "OpenAI", hint: "ChatGPT", brandHex: 0x10A37F),
        Company(id: "x", name: "X", hint: "前身是 Twitter", brandHex: 0x000000),
        Company(id: "dropbox", name: "Dropbox", hint: "雲端硬碟", brandHex: 0x0061FF),
        Company(id: "github", name: "GitHub", hint: "程式碼託管", brandHex: 0x24292F),
        Company(id: "reddit", name: "Reddit", hint: "論壇社群", brandHex: 0xFF4500),
        Company(id: "nvidia", name: "NVIDIA", hint: "顯示卡・AI 晶片", brandHex: 0x76B900),
        Company(id: "amd", name: "AMD", hint: "Ryzen 處理器", brandHex: 0xED1C24),
        Company(id: "adobe", name: "Adobe", hint: "Photoshop・PDF", brandHex: 0xFA0F00),
        Company(id: "airbnb", name: "Airbnb", hint: "訂房・民宿", brandHex: 0xFF5A5F),
        Company(id: "sony", name: "Sony", hint: "PlayStation", brandHex: 0x003791),
        Company(id: "anthropic", name: "Anthropic", hint: "Claude", brandHex: 0xD97757),
        Company(id: "mozilla", name: "Mozilla", hint: "Firefox 瀏覽器", brandHex: 0xFF7139),
        Company(id: "valve", name: "Valve", hint: "Steam 遊戲平台", brandHex: 0x1B2838),
        Company(id: "figma", name: "Figma", hint: "介面設計工具", brandHex: 0xA259FF),
        Company(id: "notion", name: "Notion", hint: "筆記・知識庫", brandHex: 0x191919),
        Company(id: "slack", name: "Slack", hint: "團隊通訊", brandHex: 0x4A154B),
        Company(id: "telegram", name: "Telegram", hint: "即時通訊", brandHex: 0x26A5E4),
        Company(id: "twitch", name: "Twitch", hint: "遊戲直播", brandHex: 0x9146FF),
        Company(id: "tiktok", name: "TikTok", hint: "短影音", brandHex: 0x111111),
        Company(id: "bluesky", name: "Bluesky", hint: "社群平台", brandHex: 0x1185FE),
        Company(id: "opera", name: "Opera", hint: "瀏覽器", brandHex: 0xFF1B2D),
        Company(id: "xiaomi", name: "小米", hint: "手機・家電", brandHex: 0xFF6900),
    ]
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
