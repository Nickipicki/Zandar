import Foundation

enum Suit: String, CaseIterable, Sendable, Hashable {
    case clubs, diamonds, hearts, spades

    var isRed: Bool { self == .hearts || self == .diamonds }

    var symbol: String {
        switch self {
        case .clubs: "♣"
        case .diamonds: "♦"
        case .hearts: "♥"
        case .spades: "♠"
        }
    }

    var spoken: String {
        switch self {
        case .clubs: String(localized: "suit.clubs", defaultValue: "Kreuz")
        case .diamonds: String(localized: "suit.diamonds", defaultValue: "Karo")
        case .hearts: String(localized: "suit.hearts", defaultValue: "Herz")
        case .spades: String(localized: "suit.spades", defaultValue: "Pik")
        }
    }
}

enum Rank: Int, CaseIterable, Sendable, Hashable {
    case ace = 1, two, three, four, five, six, seven, eight, nine, ten, jack, queen, king

    /// Numeric value for a sum. Face cards have none: a king takes only kings, a queen only queens, a jack sweeps.
    var captureValue: Int? {
        switch self {
        case .jack, .queen, .king: nil
        default: rawValue
        }
    }

    var pipValues: [Int] {
        captureValue.map { [$0] } ?? []
    }

    var face: String {
        switch self {
        case .ace: "A"
        case .jack: "J"
        case .queen: "Q"
        case .king: "K"
        default: "\(rawValue)"
        }
    }

    var isFace: Bool { self == .jack || self == .queen || self == .king }

    var spoken: String {
        switch self {
        case .ace: String(localized: "rank.ace", defaultValue: "Ass")
        case .two: String(localized: "rank.two", defaultValue: "Zwei")
        case .three: String(localized: "rank.three", defaultValue: "Drei")
        case .four: String(localized: "rank.four", defaultValue: "Vier")
        case .five: String(localized: "rank.five", defaultValue: "Fünf")
        case .six: String(localized: "rank.six", defaultValue: "Sechs")
        case .seven: String(localized: "rank.seven", defaultValue: "Sieben")
        case .eight: String(localized: "rank.eight", defaultValue: "Acht")
        case .nine: String(localized: "rank.nine", defaultValue: "Neun")
        case .ten: String(localized: "rank.ten", defaultValue: "Zehn")
        case .jack: String(localized: "rank.jack", defaultValue: "Bube")
        case .queen: String(localized: "rank.queen", defaultValue: "Dame")
        case .king: String(localized: "rank.king", defaultValue: "König")
        }
    }
}

struct Card: Identifiable, Hashable, Sendable {
    var suit: Suit
    var rank: Rank

    var id: String { "\(suit.rawValue)-\(rank.rawValue)" }

    init(_ suit: Suit, _ rank: Rank) {
        self.suit = suit
        self.rank = rank
    }

    var isJack: Bool { rank == .jack }
    var isTwoOfClubs: Bool { rank == .two && suit == .clubs }
    var isTenOfDiamonds: Bool { rank == .ten && suit == .diamonds }
    var isSpecial: Bool { isTwoOfClubs || isTenOfDiamonds }
    var shortName: String { "\(rank.face)\(suit.symbol)" }
    var spokenName: String { "\(rank.spoken) \(suit.spoken)" }

    static func standardDeck() -> [Card] {
        Suit.allCases.flatMap { suit in
            Rank.allCases.map { Card(suit, $0) }
        }
    }
}
