import Foundation

enum Phase: Equatable, Sendable {
    case playing
    case scoring
    case finished
}

enum MoveKind: Equatable, Sendable {
    case place
    case match
    case sum
    case jackSweep
}

struct Move: Equatable, Sendable {
    var kind: MoveKind
    var card: Card
    var indices: [Int]

    init(kind: MoveKind, card: Card, indices: [Int]) {
        self.kind = kind
        self.card = card
        self.indices = indices.sorted()
    }
}

struct Player: Identifiable, Equatable, Sendable {
    var id: String
    var name: String
    var isHuman: Bool
    var team: Int
    var hand: [Card]
    var captures: [Card]

    var localizedName: String {
        switch id {
        case "you": String(localized: "player.you", defaultValue: "Du")
        case "ai": String(localized: "player.ai", defaultValue: "KI")
        case "partner": String(localized: "player.partner", defaultValue: "Partner")
        case "left": String(localized: "player.left", defaultValue: "Links")
        case "right": String(localized: "player.right", defaultValue: "Rechts")
        default: name
        }
    }

    var hasTwoOfClubs: Bool { captures.contains(where: \.isTwoOfClubs) }
    var hasTenOfDiamonds: Bool { captures.contains(where: \.isTenOfDiamonds) }
}

struct DealScore: Equatable, Sendable {
    var mostCards: Int?
    var mostClubs: Int?
    var twoOfClubs: Int?
    var tenOfDiamonds: Int?

    var points: [Int: Int] {
        var result: [Int: Int] = [:]
        if let mostCards { result[mostCards, default: 0] += 2 }
        if let mostClubs { result[mostClubs, default: 0] += 1 }
        if let twoOfClubs { result[twoOfClubs, default: 0] += 1 }
        if let tenOfDiamonds { result[tenOfDiamonds, default: 0] += 1 }
        return result
    }
}

struct Game: Equatable, Sendable {
    var players: [Player]
    var table: [Card]
    var stock: [Card]
    var turn: Int
    var rules: Rules
    var score: [Int: Int]
    var phase: Phase
    var lastDeal: DealScore?
    /// Points already given for the current deal, so a category is never counted twice.
    var dealPoints: DealScore = DealScore()
    var winnerTeam: Int?
    var lastCapturer: Int?
    var seed: UInt64
    var decksPlayed: Int
    var nonce: Int

    var current: Player { players[turn] }

    var totalCards: Int {
        table.count + stock.count + players.reduce(0) { $0 + $1.hand.count + $1.captures.count }
    }

    func score(for team: Int) -> Int {
        score[team, default: 0]
    }
}
