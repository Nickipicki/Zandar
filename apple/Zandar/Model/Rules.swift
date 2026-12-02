import Foundation

struct Rules: Equatable, Sendable {
    var targetScore: Int = 11
    var isPartnership: Bool = false
    var initialTableCards: Int = 4
    var cardsPerDeal: Int = 4

    static let standard = Rules()
    static let partnership = Rules(targetScore: 21, isPartnership: true)
}
