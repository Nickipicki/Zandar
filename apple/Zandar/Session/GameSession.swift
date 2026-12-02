import SwiftUI
import UIKit

@MainActor
@Observable
final class GameSession {
    var game: Game
    var selectedCard: Card?
    var selectedOption: [Int]?
    var announcement = ""
    var isThinking = false
    var capturePulse = 0

    private var aiTask: Task<Void, Never>?

    init(rules: Rules) {
        game = Engine.newGame(rules: rules)
    }

    var you: Player { game.players[0] }

    var yourTurn: Bool {
        game.phase == .playing && game.current.isHuman && !isThinking
    }

    var options: [[Int]] {
        guard let selectedCard else { return [] }
        return Engine.captureOptions(card: selectedCard, table: game.table)
    }

    var prompt: String {
        if game.phase != .playing { return "" }
        if isThinking || !game.current.isHuman {
            return L10n.waiting(game.current.localizedName)
        }
        if selectedCard == nil {
            return L10n.chooseCard
        }
        if selectedOption == nil && !options.isEmpty {
            return L10n.chooseCapture
        }
        if let selectedOption {
            return label(for: selectedOption)
        }
        return ""
    }

    func select(_ card: Card) {
        guard yourTurn, you.hand.contains(card) else { return }
        if selectedCard == card {
            selectedCard = nil
            selectedOption = nil
            return
        }
        selectedCard = card
        let found = Engine.captureOptions(card: card, table: game.table)
        selectedOption = found.count == 1 ? found[0] : nil
    }

    func tapTable(_ index: Int) {
        guard yourTurn, selectedCard != nil else { return }
        let matching = options.filter { $0.contains(index) }
        guard !matching.isEmpty else { return }
        if let selectedOption, matching.contains(selectedOption), matching.count > 1 {
            let current = matching.firstIndex(of: selectedOption) ?? 0
            self.selectedOption = matching[(current + 1) % matching.count]
            return
        }
        selectedOption = matching.max { $0.count < $1.count }
    }

    func place() {
        guard yourTurn, let selectedCard else { return }
        commit(Move(kind: .place, card: selectedCard, indices: []))
    }

    func take() {
        guard yourTurn, let selectedCard, let selectedOption else { return }
        commit(Engine.move(
            card: selectedCard,
            indices: selectedOption,
            tableCount: game.table.count
        ))
    }

    func nextDeck() {
        guard game.phase == .scoring else { return }
        withMotion {
            game = Engine.nextDeck(game)
            selectedCard = nil
            selectedOption = nil
            announcement = ""
        }
        scheduleOpponents()
    }

    func restart() {
        stop()
        let rules = game.rules
        withMotion {
            game = Engine.newGame(rules: rules)
            selectedCard = nil
            selectedOption = nil
            announcement = ""
            capturePulse = 0
        }
        scheduleOpponents()
    }

    func stop() {
        aiTask?.cancel()
        aiTask = nil
        isThinking = false
    }

    func label(for option: [Int]) -> String {
        guard let selectedCard else { return "" }
        if selectedCard.isJack && option.count == game.table.count && !game.table.isEmpty {
            return L10n.allCards
        }
        return option.compactMap { game.table.indices.contains($0) ? game.table[$0].shortName : nil }
            .joined(separator: " + ")
    }

    func scheduleOpponents() {
        aiTask?.cancel()
        guard game.phase == .playing, !game.current.isHuman else {
            isThinking = false
            return
        }
        isThinking = true
        aiTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(680))
            guard let self, !Task.isCancelled else { return }
            self.playOpponent()
        }
    }

    private func playOpponent() {
        guard game.phase == .playing, !game.current.isHuman else {
            isThinking = false
            return
        }
        commit(AI.choose(game))
    }

    private func commit(_ move: Move) {
        announcement = Self.describe(move, in: game)
        withMotion {
            game = Engine.apply(move, to: game)
            selectedCard = nil
            selectedOption = nil
            capturePulse += 1
        }
        if !announcement.isEmpty {
            AccessibilityNotification.Announcement(announcement).post()
        }
        scheduleOpponents()
    }

    private func withMotion(_ changes: () -> Void) {
        let animation: Animation = UIAccessibility.isReduceMotionEnabled
            ? .linear(duration: 0.01)
            : .spring(duration: 0.42, bounce: 0.18)
        withAnimation(animation, changes)
    }

    private static func describe(_ move: Move, in game: Game) -> String {
        let name = game.current.localizedName
        switch move.kind {
        case .place:
            if move.card.isJack && game.table.isEmpty {
                return L10n.dried(name)
            }
            return L10n.placed(name, move.card.shortName)
        case .jackSweep:
            return L10n.swept(name)
        case .match, .sum:
            let detail = move.indices.compactMap { game.table.indices.contains($0) ? game.table[$0].shortName : nil }
                .joined(separator: " + ")
            return L10n.takes(name, detail)
        }
    }
}
