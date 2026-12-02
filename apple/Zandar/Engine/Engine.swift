import Foundation

struct SplitMix64: RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
}

enum Engine {
    static let deckCap = 12

    static func newGame(rules: Rules, seed: UInt64 = UInt64.random(in: 1...999_999_999)) -> Game {
        let resolved = seed == 0 ? 0xA5A5_F00D : seed
        var rng = SplitMix64(state: resolved)
        var deck = Card.standardDeck()
        deck.shuffle(using: &rng)
        let table = Array(deck.prefix(rules.initialTableCards))
        deck.removeFirst(min(rules.initialTableCards, deck.count))
        let players = makePlayers(rules)
        var game = Game(
            players: players,
            table: table,
            stock: deck,
            turn: 0,
            rules: rules,
            score: Dictionary(uniqueKeysWithValues: Set(players.map(\.team)).map { ($0, 0) }),
            phase: .playing,
            lastDeal: nil,
            winnerTeam: nil,
            lastCapturer: nil,
            seed: resolved,
            decksPlayed: 1,
            nonce: 0
        )
        dealHands(&game)
        return game
    }

    static func nextDeck(_ game: Game) -> Game {
        guard game.phase == .scoring else { return game }
        var game = game
        game.decksPlayed += 1
        var rng = SplitMix64(state: game.seed &+ UInt64(game.decksPlayed) &* 0x9E3779B97F4A7C15)
        var deck = Card.standardDeck()
        deck.shuffle(using: &rng)
        for index in game.players.indices {
            game.players[index].hand = []
            game.players[index].captures = []
        }
        game.table = Array(deck.prefix(game.rules.initialTableCards))
        deck.removeFirst(min(game.rules.initialTableCards, deck.count))
        game.stock = deck
        game.turn = 0
        game.lastCapturer = nil
        game.lastDeal = nil
        game.dealPoints = DealScore()
        game.phase = .playing
        dealHands(&game)
        game.nonce += 1
        return game
    }

    static func legalMoves(_ game: Game) -> [Move] {
        guard game.phase == .playing, game.players.indices.contains(game.turn) else { return [] }
        var moves: [Move] = []
        for card in game.players[game.turn].hand {
            let options = captureOptions(card: card, table: game.table)
            if options.isEmpty {
                moves.append(Move(kind: .place, card: card, indices: []))
            } else {
                for option in options {
                    moves.append(move(card: card, indices: option, tableCount: game.table.count))
                }
            }
        }
        return moves
    }

    /// A jack sweeps the whole table. Kings and queens take only their own rank.
    /// Number cards and aces also take two or more cards that sum to their value.
    /// One card of a rank takes every table card of that rank.
    static func captureOptions(card: Card, table: [Card]) -> [[Int]] {
        guard !table.isEmpty else { return [] }
        if card.isJack {
            return [Array(table.indices)]
        }

        var found: Set<[Int]> = []
        let sameRank = table.indices.filter { table[$0].rank == card.rank }
        if !sameRank.isEmpty {
            found.insert(Array(sameRank))
        }
        if let value = card.rank.captureValue {
            for combo in sumCombinations(table: table, target: value) {
                found.insert(combo)
            }
        }
        return found.sorted { lhs, rhs in
            if lhs.count != rhs.count { return lhs.count > rhs.count }
            return lhs.lexicographicallyPrecedes(rhs)
        }
    }

    static func apply(_ move: Move, to game: Game) -> Game {
        guard game.phase == .playing else { return game }
        guard legalMoves(game).contains(move) else {
            assertionFailure("Illegal move")
            return game
        }

        var game = game
        guard let handIndex = game.players[game.turn].hand.firstIndex(of: move.card) else { return game }
        game.players[game.turn].hand.remove(at: handIndex)

        var captured = false
        switch move.kind {
        case .place:
            game.table.append(move.card)
        case .match, .sum:
            var taken = [move.card]
            for index in move.indices.sorted(by: >) where game.table.indices.contains(index) {
                taken.append(game.table.remove(at: index))
            }
            game.players[game.turn].captures.append(contentsOf: taken)
            game.lastCapturer = game.turn
            captured = true
        case .jackSweep:
            game.players[game.turn].captures.append(move.card)
            game.players[game.turn].captures.append(contentsOf: game.table)
            game.table.removeAll()
            game.lastCapturer = game.turn
            captured = true
        }

        if captured {
            awardLivePoints(&game)
        }
        if game.phase == .playing {
            if game.players.allSatisfy({ $0.hand.isEmpty }) {
                closeHands(&game)
            } else {
                game.turn = (game.turn + 1) % game.players.count
                skipEmpty(&game)
            }
        }
        game.nonce += 1
        return game
    }

    /// Awards points that are already decided: 2♣ and 10♦ on capture, majorities once they cannot be caught.
    static func settle(_ game: Game) -> Game {
        var game = game
        awardLivePoints(&game)
        return game
    }

    static func scoreDeal(_ game: Game) -> DealScore {
        let teams = Set(game.players.map(\.team)).sorted()
        func captured(_ team: Int) -> [Card] {
            game.players.filter { $0.team == team }.flatMap(\.captures)
        }
        func strictWinner(_ value: (Int) -> Int) -> Int? {
            var best = Int.min
            var leader: Int?
            var tied = false
            for team in teams {
                let score = value(team)
                if score > best {
                    best = score
                    leader = team
                    tied = false
                } else if score == best {
                    tied = true
                }
            }
            guard best > 0, !tied else { return nil }
            return leader
        }

        return DealScore(
            mostCards: strictWinner { captured($0).count },
            mostClubs: strictWinner { captured($0).filter { $0.suit == .clubs }.count },
            twoOfClubs: teams.first { captured($0).contains(where: \.isTwoOfClubs) },
            tenOfDiamonds: teams.first { captured($0).contains(where: \.isTenOfDiamonds) }
        )
    }

    static func move(card: Card, indices: [Int], tableCount: Int) -> Move {
        let kind: MoveKind
        if indices.isEmpty {
            kind = .place
        } else if card.isJack && tableCount > 0 && indices.count == tableCount {
            kind = .jackSweep
        } else if card.rank == .queen || card.rank == .king || indices.count == 1 {
            kind = .match
        } else {
            kind = .sum
        }
        return Move(kind: kind, card: card, indices: indices)
    }

    private static func makePlayers(_ rules: Rules) -> [Player] {
        func player(_ id: String, human: Bool, team: Int) -> Player {
            Player(id: id, name: id, isHuman: human, team: team, hand: [], captures: [])
        }
        if rules.isPartnership {
            return [
                player("you", human: true, team: 0),
                player("right", human: false, team: 1),
                player("partner", human: false, team: 0),
                player("left", human: false, team: 1),
            ]
        }
        return [
            player("you", human: true, team: 0),
            player("ai", human: false, team: 1),
        ]
    }

    private static func dealHands(_ game: inout Game) {
        let seats = game.players.count
        guard seats > 0 else { return }
        for _ in 0..<game.rules.cardsPerDeal {
            for step in 0..<seats {
                guard !game.stock.isEmpty else { return }
                let seat = (game.turn + step) % seats
                game.players[seat].hand.append(game.stock.removeFirst())
            }
        }
    }

    /// Points that are already decided are on the score. The end of a deal only settles what is left.
    private static func closeHands(_ game: inout Game) {
        if game.stock.isEmpty {
            if let taker = game.lastCapturer, !game.table.isEmpty {
                game.players[taker].captures.append(contentsOf: game.table)
                game.table.removeAll()
            }
            awardLivePoints(&game)
            guard game.phase == .playing else { return }
            if game.decksPlayed >= deckCap {
                game.winnerTeam = leadingTeam(game)
                game.phase = .finished
            } else {
                game.phase = .scoring
            }
        } else {
            game.turn = (game.turn + 1) % game.players.count
            dealHands(&game)
            skipEmpty(&game)
        }
    }

    private static func skipEmpty(_ game: inout Game) {
        guard game.phase == .playing, !game.players.isEmpty else { return }
        var steps = 0
        while game.players[game.turn].hand.isEmpty && steps < game.players.count {
            game.turn = (game.turn + 1) % game.players.count
            steps += 1
        }
        if game.players.allSatisfy({ $0.hand.isEmpty }) {
            closeHands(&game)
        }
    }

    private static func awardLivePoints(_ game: inout Game) {
        guard game.phase == .playing else { return }
        var deal = game.dealPoints
        let teams = Set(game.players.map(\.team)).sorted()
        func captured(_ team: Int) -> [Card] {
            game.players.filter { $0.team == team }.flatMap(\.captures)
        }
        let roundOver = game.stock.isEmpty && game.players.allSatisfy { $0.hand.isEmpty }
        let loose = game.table + game.stock + game.players.flatMap(\.hand)
        let remaining = roundOver ? 0 : loose.count
        let remainingClubs = roundOver ? 0 : loose.filter { $0.suit == .clubs }.count

        if deal.mostCards == nil {
            for team in teams {
                let mine = captured(team).count
                let others = teams.filter { $0 != team }.map { captured($0).count }.max() ?? 0
                if mine > others + remaining && mine > 0 {
                    deal.mostCards = team
                    game.score[team, default: 0] += 2
                    break
                }
            }
        }
        if deal.mostClubs == nil {
            for team in teams {
                let mine = captured(team).filter { $0.suit == .clubs }.count
                let others = teams.filter { $0 != team }.map { captured($0).filter { $0.suit == .clubs }.count }.max() ?? 0
                if mine > others + remainingClubs && mine > 0 {
                    deal.mostClubs = team
                    game.score[team, default: 0] += 1
                    break
                }
            }
        }
        if deal.twoOfClubs == nil, let team = teams.first(where: { captured($0).contains(where: \.isTwoOfClubs) }) {
            deal.twoOfClubs = team
            game.score[team, default: 0] += 1
        }
        if deal.tenOfDiamonds == nil, let team = teams.first(where: { captured($0).contains(where: \.isTenOfDiamonds) }) {
            deal.tenOfDiamonds = team
            game.score[team, default: 0] += 1
        }

        game.dealPoints = deal
        let awarded = deal.mostCards != nil || deal.mostClubs != nil || deal.twoOfClubs != nil || deal.tenOfDiamonds != nil
        if roundOver || awarded {
            game.lastDeal = deal
        }
        if let winner = winnerIfTargetReached(game) {
            game.winnerTeam = winner
            game.phase = .finished
        }
    }

    private static func winnerIfTargetReached(_ game: Game) -> Int? {
        let teams = Set(game.players.map(\.team))
        let reached = teams.filter { game.score(for: $0) >= game.rules.targetScore }
        guard !reached.isEmpty else { return nil }
        let best = reached.map { game.score(for: $0) }.max() ?? 0
        let leaders = reached.filter { game.score(for: $0) == best }
        return leaders.count == 1 ? leaders.first : nil
    }

    private static func leadingTeam(_ game: Game) -> Int? {
        let teams = Set(game.players.map(\.team)).sorted()
        var best = -1
        var leader: Int?
        for team in teams {
            let value = game.score(for: team)
            if value > best {
                best = value
                leader = team
            } else if value == best {
                leader = nil
            }
        }
        return leader
    }

    private static func sumCombinations(table: [Card], target: Int) -> [[Int]] {
        let options = table.map(\.rank.pipValues)
        var results: Set<[Int]> = []

        func walk(_ start: Int, _ sum: Int, _ combo: [Int]) {
            if sum == target && combo.count >= 2 {
                results.insert(combo)
                return
            }
            if sum >= target || start >= table.count { return }
            for index in start..<table.count {
                for value in options[index] where sum + value <= target {
                    walk(index + 1, sum + value, combo + [index])
                }
            }
        }

        walk(0, 0, [])
        return Array(results)
    }
}
