import Foundation

enum AI {
    static func choose(_ game: Game) -> Move {
        let moves = Engine.legalMoves(game)
        precondition(!moves.isEmpty, "The current player has no move")
        return moves.max { lhs, rhs in
            let left = score(lhs, game)
            let right = score(rhs, game)
            if abs(left - right) > 0.05 { return left < right }
            if lhs.indices.count != rhs.indices.count { return lhs.indices.count < rhs.indices.count }
            return lhs.card.id > rhs.card.id
        }!
    }

    private static func score(_ move: Move, _ game: Game) -> Double {
        let team = game.players[game.turn].team
        switch move.kind {
        case .place:
            var value = -Double(move.card.rank.captureValue ?? 6) * 0.12
            if move.card.isSpecial { value -= 6 }
            if move.card.isJack { value -= 5 }
            if move.card.rank == .queen || move.card.rank == .king { value -= 2.4 }
            if move.card.suit == .clubs { value -= 0.8 }
            return value
        case .jackSweep:
            return 8 + Double(game.table.count) * 1.5 + worth(of: game.table + [move.card], team: team, game: game)
        case .match, .sum:
            let taken = move.indices.compactMap { game.table.indices.contains($0) ? game.table[$0] : nil }
            return 4 + Double(taken.count) * 1.35 + worth(of: taken + [move.card], team: team, game: game)
        }
    }

    private static func worth(of cards: [Card], team: Int, game: Game) -> Double {
        var value = 0.0
        for card in cards {
            if card.isTwoOfClubs || card.isTenOfDiamonds { value += 18 }
            if card.suit == .clubs { value += 3.2 }
        }
        let own = game.players.filter { $0.team == team }.reduce(0) { $0 + $1.captures.count }
        let other = game.players.filter { $0.team != team }.reduce(0) { $0 + $1.captures.count }
        if own + cards.count > other { value += 4 }
        return value
    }
}
