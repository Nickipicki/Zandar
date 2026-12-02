import SwiftUI

struct DealSheet: View {
    var session: GameSession
    var onExit: () -> Void

    private var game: Game { session.game }

    var body: some View {
        NavigationStack {
            List {
                if game.phase == .finished {
                    Section {
                        VStack(spacing: 10) {
                            Image(systemName: game.winnerTeam == nil ? "equal" : "trophy.fill")
                                .font(.largeTitle)
                                .foregroundStyle(Color.accentColor)
                                .symbolEffect(.bounce)
                            Text(resultText)
                                .font(.title2.bold())
                                .multilineTextAlignment(.center)
                            Text(L10n.target(game.rules.targetScore))
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    }
                }

                if let deal = game.lastDeal {
                    Section {
                        scoreLine(L10n.scoreCards, team: deal.mostCards, points: 2)
                        scoreLine(L10n.scoreClubs, team: deal.mostClubs, points: 1)
                        scoreLine(L10n.scoreTwo, team: deal.twoOfClubs, points: 1)
                        scoreLine(L10n.scoreTen, team: deal.tenOfDiamonds, points: 1)
                    } header: {
                        Text(L10n.dealSection)
                    }
                }

                Section {
                    ForEach(teams, id: \.self) { team in
                        LabeledContent(teamName(team), value: "\(game.score(for: team))")
                            .monospacedDigit()
                    }
                } header: {
                    Text(L10n.totalSection)
                }
            }
            .navigationTitle(game.phase == .finished ? L10n.gameTitle : L10n.dealTitle)
            .navigationBarTitleDisplayMode(.inline)
            .safeAreaBar(edge: .bottom) {
                footer
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
            }
        }
        .interactiveDismissDisabled()
        .presentationDetents(game.phase == .finished ? [.large] : [.medium, .large])
        .presentationDragIndicator(.hidden)
    }

    @ViewBuilder
    private var footer: some View {
        if game.phase == .finished {
            VStack(spacing: 10) {
                Button(action: session.restart) {
                    Text(L10n.newGame)
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glassProminent)
                .controlSize(.large)
                Button(action: onExit) {
                    Text(L10n.done)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
            }
        } else {
            Button(action: session.nextDeck) {
                Text(L10n.nextDeal)
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
        }
    }

    private var roundSettled: Bool {
        game.stock.isEmpty && game.table.isEmpty && game.players.allSatisfy { $0.hand.isEmpty }
    }

    private var teams: [Int] {
        Array(Set(game.players.map(\.team))).sorted()
    }

    private var resultText: String {
        guard let team = game.winnerTeam else { return L10n.resultDraw }
        if game.rules.isPartnership {
            return team == 0 ? L10n.resultTeam : L10n.resultOpponents
        }
        let humanTeam = game.players.first { $0.isHuman }?.team
        return team == humanTeam ? L10n.resultYou : L10n.resultAI
    }

    private func teamName(_ team: Int) -> String {
        if game.rules.isPartnership {
            return team == 0 ? L10n.yourTeam : L10n.opponents
        }
        return game.players.first { $0.team == team }?.localizedName ?? ""
    }

    private func scoreLine(_ title: String, team: Int?, points: Int) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(team.map(teamName) ?? (roundSettled ? L10n.tie : L10n.pending))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(team == nil ? "–" : "+\(points)")
                .font(.headline.monospacedDigit())
                .foregroundStyle(team == nil ? Color.secondary : Color.accentColor)
        }
        .accessibilityElement(children: .combine)
    }
}
