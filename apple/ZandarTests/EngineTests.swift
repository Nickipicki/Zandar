import XCTest
@testable import Zandar

final class EngineTests: XCTestCase {
    func testOpeningDealIsAFullDeck() {
        for seed in UInt64(1)...30 {
            let game = Engine.newGame(rules: .standard, seed: seed)
            XCTAssertEqual(game.totalCards, 52, "seed \(seed)")
            XCTAssertEqual(game.table.count, 4)
            XCTAssertEqual(game.players[0].hand.count, 4)
            XCTAssertEqual(game.players[1].hand.count, 4)
            XCTAssertEqual(game.players.count, 2)
        }
    }

    func testPartnershipSeats() {
        let game = Engine.newGame(rules: .partnership, seed: 7)
        XCTAssertEqual(game.players.map(\.id), ["you", "right", "partner", "left"])
        XCTAssertEqual(game.players[0].team, game.players[2].team)
        XCTAssertEqual(game.players[1].team, game.players[3].team)
        XCTAssertEqual(game.totalCards, 52)
        XCTAssertEqual(game.players.reduce(0) { $0 + $1.hand.count }, 16)
    }

    func testRankAndSumCaptures() {
        let seven = Card(.hearts, .seven)
        let table = [Card(.clubs, .seven), Card(.clubs, .three), Card(.diamonds, .four)]
        let options = Engine.captureOptions(card: seven, table: table)
        XCTAssertTrue(options.contains([0]))
        XCTAssertTrue(options.contains([1, 2]))
    }

    func testIronRuleForbidsPlacingACapturingCard() {
        var game = scratch(
            hands: [[Card(.hearts, .seven)], [Card(.spades, .nine)]],
            table: [Card(.clubs, .seven)],
            stock: [Card(.diamonds, .four)]
        )
        let moves = Engine.legalMoves(game).filter { $0.card == Card(.hearts, .seven) }
        XCTAssertFalse(moves.contains { $0.kind == .place })
        XCTAssertEqual(moves.map(\.kind), [.match])
    }

    func testAceIsOneAndDoesNotTakeAJack() {
        XCTAssertTrue(Engine.captureOptions(card: Card(.spades, .ace), table: [Card(.hearts, .jack)]).isEmpty)
        let table = [Card(.hearts, .ace), Card(.clubs, .four), Card(.diamonds, .five)]
        XCTAssertEqual(Engine.captureOptions(card: Card(.spades, .ace), table: table), [[0]])
    }

    func testFaceCardsCaptureOnlyTheirOwnRank() {
        let table = [Card(.hearts, .queen), Card(.clubs, .five), Card(.diamonds, .four), Card(.spades, .king)]
        XCTAssertEqual(Engine.captureOptions(card: Card(.clubs, .queen), table: table), [[0]])
        XCTAssertEqual(Engine.captureOptions(card: Card(.hearts, .king), table: table), [[3]])
        XCTAssertTrue(Engine.captureOptions(card: Card(.spades, .queen), table: [Card(.hearts, .king)]).isEmpty)
    }

    func testJackSweepsTheTableAndDriesOnAnEmptyOne() {
        let table = [Card(.hearts, .five), Card(.diamonds, .nine)]
        XCTAssertEqual(Engine.captureOptions(card: Card(.clubs, .jack), table: table), [[0, 1]])
        XCTAssertTrue(Engine.captureOptions(card: Card(.clubs, .jack), table: []).isEmpty)
    }

    func testTwoOfClubsScoresImmediatelyAndCanEndTheGame() {
        var game = scratch(
            hands: [[Card(.clubs, .two)], [Card(.spades, .nine)]],
            table: [Card(.hearts, .two)],
            stock: [Card(.diamonds, .four), Card(.spades, .five), Card(.hearts, .six), Card(.clubs, .eight)]
        )
        game.score = [0: 10, 1: 0]
        game = Engine.apply(
            Engine.move(card: Card(.clubs, .two), indices: [0], tableCount: 1),
            to: game
        )
        XCTAssertEqual(game.phase, .finished)
        XCTAssertEqual(game.winnerTeam, 0)
        XCTAssertEqual(game.score[0], 11)
        XCTAssertEqual(game.players[1].hand.count, 1)
    }

    func testMajorityLocksOnlyWhenItCannotBeCaught() {
        let deck = Card.standardDeck().filter { !$0.isTwoOfClubs && !$0.isTenOfDiamonds && $0.suit != .clubs }
        var open = scratch(
            hands: [Array(deck[0..<2]), Array(deck[2..<4])],
            table: [],
            stock: []
        )
        open.players[0].captures = Array(deck[4..<8])
        open.players[1].captures = Array(deck[8..<11])
        let unlocked = Engine.settle(open)
        XCTAssertNil(unlocked.dealPoints.mostCards)
        XCTAssertEqual(unlocked.score[0], 0)

        var locked = open
        locked.players[0].hand = []
        locked.players[1].hand = []
        let settled = Engine.settle(locked)
        XCTAssertEqual(settled.dealPoints.mostCards, 0)
        XCTAssertEqual(settled.score[0], 2)
    }

    func testLastCapturerTakesTheTable() {
        var game = scratch(
            hands: [[Card(.hearts, .seven)], [Card(.spades, .nine)]],
            table: [Card(.clubs, .seven), Card(.diamonds, .three)],
            stock: []
        )
        let match = Engine.move(card: Card(.hearts, .seven), indices: [0], tableCount: 2)
        game = Engine.apply(match, to: game)
        XCTAssertEqual(game.turn, 1)
        game = Engine.apply(Move(kind: .place, card: Card(.spades, .nine), indices: []), to: game)
        XCTAssertEqual(game.phase, .scoring)
        XCTAssertTrue(game.table.isEmpty)
        XCTAssertTrue(game.players[0].captures.contains(Card(.diamonds, .three)))
        XCTAssertTrue(game.players[0].captures.contains(Card(.spades, .nine)))
        XCTAssertTrue(game.players[1].captures.isEmpty)
    }

    func testRefillKeepsTheTableAndDoesNotScore() {
        let filler = Card.standardDeck().filter {
            ![Card(.hearts, .seven), Card(.spades, .nine), Card(.clubs, .seven)].contains($0)
        }
        var game = scratch(
            hands: [[Card(.hearts, .seven)], [Card(.spades, .nine)]],
            table: [Card(.clubs, .seven)],
            stock: Array(filler.prefix(8))
        )
        game = Engine.apply(
            Engine.move(card: Card(.hearts, .seven), indices: [0], tableCount: 1),
            to: game
        )
        game = Engine.apply(Move(kind: .place, card: Card(.spades, .nine), indices: []), to: game)
        XCTAssertEqual(game.phase, .playing)
        XCTAssertEqual(game.score, [0: 0, 1: 0])
        XCTAssertFalse(game.table.isEmpty)
        XCTAssertEqual(game.players[0].hand.count, 4)
        XCTAssertEqual(game.players[1].hand.count, 4)
        XCTAssertNil(game.lastDeal)
    }

    func testScoreCategories() {
        var game = scratch(hands: [[], []], table: [], stock: [])
        game.players[0].captures = [
            Card(.clubs, .two),
            Card(.clubs, .three),
            Card(.hearts, .four),
        ]
        game.players[1].captures = [
            Card(.diamonds, .ten),
            Card(.spades, .five),
        ]
        let deal = Engine.settle(game).dealPoints
        XCTAssertEqual(deal.mostCards, 0)
        XCTAssertEqual(deal.mostClubs, 0)
        XCTAssertEqual(deal.twoOfClubs, 0)
        XCTAssertEqual(deal.tenOfDiamonds, 1)
        XCTAssertEqual(deal.points[0], 4)
        XCTAssertEqual(deal.points[1], 1)
    }

    func testTiedMajorityScoresNothing() {
        var game = scratch(hands: [[], []], table: [], stock: [])
        game.players[0].captures = [Card(.hearts, .two), Card(.spades, .three)]
        game.players[1].captures = [Card(.diamonds, .four), Card(.hearts, .five)]
        let deal = Engine.settle(game).dealPoints
        XCTAssertNil(deal.mostCards)
        XCTAssertNil(deal.mostClubs)
        XCTAssertEqual(deal.points, [:])
    }

    func testRandomGamesConserveTheDeckAndFinish() {
        for seed in UInt64(1)...12 {
            let rules = seed.isMultiple(of: 2) ? Rules.standard : Rules.partnership
            var game = Engine.newGame(rules: rules, seed: seed)
            var steps = 0
            while game.phase != .finished && steps < 2500 {
                XCTAssertEqual(game.totalCards, 52, "seed \(seed) step \(steps)")
                if game.phase == .scoring {
                    game = Engine.nextDeck(game)
                } else {
                    game = Engine.apply(AI.choose(game), to: game)
                }
                steps += 1
            }
            XCTAssertEqual(game.phase, .finished, "seed \(seed) did not finish")
            XCTAssertEqual(game.totalCards, 52)
        }
    }

    private func scratch(hands: [[Card]], table: [Card], stock: [Card]) -> Game {
        var players: [Player] = []
        for (index, hand) in hands.enumerated() {
            players.append(Player(
                id: "p\(index)",
                name: "P\(index)",
                isHuman: index == 0,
                team: index,
                hand: hand,
                captures: []
            ))
        }
        var score: [Int: Int] = [:]
        for player in players { score[player.team] = 0 }
        return Game(
            players: players,
            table: table,
            stock: stock,
            turn: 0,
            rules: .standard,
            score: score,
            phase: .playing,
            lastDeal: nil,
            winnerTeam: nil,
            lastCapturer: nil,
            seed: 1,
            decksPlayed: 1,
            nonce: 0
        )
    }
}
