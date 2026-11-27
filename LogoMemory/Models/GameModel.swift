import SwiftUI
import Observation

enum GameState {
    case ready
    case playing
    case paused
    case won
    case lost
}

/// 配對或扣時間時，在畫面上方飄出的提示文字
struct FloatingMessage: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let isPositive: Bool
}

/// 遊戲的所有狀態都放在這裡，View 只負責顯示與把點擊轉交給它。
@MainActor
@Observable
final class GameModel {
    // MARK: - 給 View 讀取的狀態

    private(set) var cards: [Card] = []
    private(set) var state: GameState = .ready
    private(set) var difficulty: Difficulty = .normal
    private(set) var timeRemaining = 0
    private(set) var elapsedSeconds = 0
    private(set) var moves = 0
    private(set) var score = 0
    private(set) var combo = 0
    private(set) var bestCombo = 0
    /// 翻錯時要抖動的兩張卡
    private(set) var shakingCardIDs: Set<UUID> = []
    private(set) var floatingMessage: FloatingMessage?

    // MARK: - 規則參數

    static let mismatchPenaltySeconds = 3
    static let matchBaseScore = 100
    static let comboBonus = 50
    static let timeBonusPerSecond = 10

    private(set) var penaltyEnabled = true

    // MARK: - 內部狀態

    private var selectedIndex: Int?
    private var isResolvingMismatch = false
    private var timerTask: Task<Void, Never>?
    private var mismatchTask: Task<Void, Never>?

    // MARK: - 衍生資料

    var totalPairs: Int { difficulty.pairCount }
    var matchedPairs: Int { cards.filter(\.isMatched).count / 2 }
    var timeProgress: Double {
        guard difficulty.timeLimit > 0 else { return 0 }
        return Double(timeRemaining) / Double(difficulty.timeLimit)
    }
    var isFinished: Bool { state == .won || state == .lost }

    // MARK: - 遊戲流程

    func start(difficulty: Difficulty, penaltyEnabled: Bool) {
        timerTask?.cancel()
        mismatchTask?.cancel()

        self.difficulty = difficulty
        self.penaltyEnabled = penaltyEnabled
        timeRemaining = difficulty.timeLimit
        elapsedSeconds = 0
        moves = 0
        score = 0
        combo = 0
        bestCombo = 0
        selectedIndex = nil
        isResolvingMismatch = false
        shakingCardIDs = []
        floatingMessage = nil

        let companies = Company.all.shuffled().prefix(difficulty.pairCount)
        cards = companies.flatMap { company in
            [Card(company: company, face: .logo), Card(company: company, face: .name)]
        }.shuffled()

        state = .playing
        startTimer()
    }

    /// 遊戲結束後用同樣的設定再玩一次
    func replay() {
        start(difficulty: difficulty, penaltyEnabled: penaltyEnabled)
    }

    func pause() {
        guard state == .playing else { return }
        state = .paused
        timerTask?.cancel()
    }

    func resume() {
        guard state == .paused else { return }
        state = .playing
        startTimer()
    }

    func quit() {
        timerTask?.cancel()
        mismatchTask?.cancel()
        state = .ready
    }

    // MARK: - 翻牌

    func flip(_ card: Card) {
        guard state == .playing, !isResolvingMismatch,
              let index = cards.firstIndex(where: { $0.id == card.id }),
              !cards[index].isFaceUp, !cards[index].isMatched
        else { return }

        cards[index].isFaceUp = true
        SoundManager.shared.play(.flip)

        guard let firstIndex = selectedIndex else {
            selectedIndex = index
            return
        }

        selectedIndex = nil
        moves += 1

        if cards[firstIndex].company == cards[index].company {
            handleMatch(firstIndex, index)
        } else {
            handleMismatch(firstIndex, index)
        }
    }

    private func handleMatch(_ first: Int, _ second: Int) {
        cards[first].isMatched = true
        cards[second].isMatched = true
        combo += 1
        bestCombo = max(bestCombo, combo)

        let gain = Self.matchBaseScore + (combo - 1) * Self.comboBonus
        score += gain
        let comboText = combo >= 2 ? "  Combo x\(combo)" : ""
        floatingMessage = FloatingMessage(text: "+\(gain)\(comboText)", isPositive: true)
        SoundManager.shared.play(.match)

        if matchedPairs == totalPairs {
            finish(won: true)
        }
    }

    private func handleMismatch(_ first: Int, _ second: Int) {
        combo = 0
        isResolvingMismatch = true
        let ids: Set<UUID> = [cards[first].id, cards[second].id]
        shakingCardIDs = ids
        SoundManager.shared.play(.mismatch)

        if penaltyEnabled {
            timeRemaining = max(0, timeRemaining - Self.mismatchPenaltySeconds)
            floatingMessage = FloatingMessage(text: "-\(Self.mismatchPenaltySeconds) 秒", isPositive: false)
        }

        // 讓玩家看一下兩張牌，再蓋回去
        mismatchTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(800))
            guard let self, !Task.isCancelled else { return }
            for i in self.cards.indices where ids.contains(self.cards[i].id) {
                self.cards[i].isFaceUp = false
            }
            self.shakingCardIDs = []
            self.isResolvingMismatch = false
            if self.state == .playing, self.timeRemaining <= 0 {
                self.finish(won: false)
            }
        }
    }

    // MARK: - 計時

    private func startTimer() {
        timerTask?.cancel()
        timerTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard let self, !Task.isCancelled else { return }
                self.tick()
            }
        }
    }

    private func tick() {
        guard state == .playing else { return }
        elapsedSeconds += 1
        timeRemaining = max(0, timeRemaining - 1)

        if timeRemaining == 0 {
            finish(won: false)
        } else if timeRemaining <= 10 {
            SoundManager.shared.play(.tick)
        }
    }

    private func finish(won: Bool) {
        timerTask?.cancel()
        if won {
            let bonus = timeRemaining * Self.timeBonusPerSecond
            score += bonus
            state = .won
            SoundManager.shared.play(.win)
        } else {
            state = .lost
            mismatchTask?.cancel()
            shakingCardIDs = []
            isResolvingMismatch = false
            // 時間到時把答案全部翻開
            for i in cards.indices {
                cards[i].isFaceUp = true
            }
            SoundManager.shared.play(.lose)
        }
    }

    /// 過關時的時間獎勵（給結算畫面顯示）
    var timeBonus: Int { state == .won ? timeRemaining * Self.timeBonusPerSecond : 0 }
}
