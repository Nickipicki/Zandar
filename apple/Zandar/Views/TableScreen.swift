import SwiftUI

struct TableScreen: View {
    @Bindable var session: GameSession
    var onExit: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var confirmExit = false
    @State private var capturesID: String?

    var body: some View {
        let game = session.game
        GeometryReader { geo in
            let wide = geo.size.width > 700
            let tableWidth: CGFloat = {
                if game.table.count > 10 { return wide ? 68 : 54 }
                return wide ? 78 : 64
            }()

            ScrollView {
                VStack(spacing: 16) {
                    scoreRow
                    opponentRow
                    table(cardWidth: tableWidth)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 12)
                .frame(maxWidth: 860)
                .frame(maxWidth: .infinity)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .background { FeltBackground() }
        .navigationTitle("Žandar")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .tabBar)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .preferredColorScheme(.dark)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(L10n.close, systemImage: "xmark") {
                    confirmExit = true
                }
            }
        }
        .safeAreaBar(edge: .bottom) {
            dock
        }
        .confirmationDialog(L10n.endTitle, isPresented: $confirmExit, titleVisibility: .visible) {
            Button(L10n.leave, role: .destructive) {
                session.stop()
                onExit()
            }
            Button(L10n.stay, role: .cancel) {}
        } message: {
            Text(L10n.endMessage)
        }
        .sheet(isPresented: summaryPresented) {
            DealSheet(session: session, onExit: {
                session.stop()
                onExit()
            })
        }
        .sheet(isPresented: capturesPresented) {
            if let capturesID, let player = game.players.first(where: { $0.id == capturesID }) {
                CapturesSheet(name: player.localizedName, cards: player.captures)
            }
        }
        .sensoryFeedback(.selection, trigger: session.selectedCard) { _, new in new != nil }
        .sensoryFeedback(.impact(weight: .medium), trigger: session.capturePulse)
        .onAppear { session.scheduleOpponents() }
    }

    private var summaryPresented: Binding<Bool> {
        Binding(
            get: { session.game.phase != .playing },
            set: { _ in }
        )
    }

    private var capturesPresented: Binding<Bool> {
        Binding(
            get: { capturesID != nil },
            set: { if !$0 { capturesID = nil } }
        )
    }

    private var scoreRow: some View {
        HStack(alignment: .center, spacing: 12) {
            GlassEffectContainer(spacing: 12) {
                HStack(spacing: 12) {
                    scorePill(team: 0)
                    scorePill(team: 1)
                }
            }
            Spacer(minLength: 8)
            stockPill
        }
    }

    private func scorePill(team: Int) -> some View {
        let name = teamName(team)
        let points = session.game.score(for: team)
        return HStack(spacing: 8) {
            Text(name)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text("\(points)")
                .font(.title3.weight(.bold).monospacedDigit())
                .contentTransition(.numericText())
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .glassEffect(.regular, in: Capsule())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(L10n.points(name, points))
    }

    private var stockPill: some View {
        HStack(spacing: 6) {
            CardView(faceDown: true, width: 18)
                .accessibilityHidden(true)
            Text("\(session.game.stock.count)")
                .font(.subheadline.weight(.semibold).monospacedDigit())
        }
        .padding(.leading, 4)
        .padding(.trailing, 10)
        .padding(.vertical, 4)
        .glassEffect(.regular, in: Capsule())
        .accessibilityLabel(L10n.stock(session.game.stock.count))
    }

    private var opponentRow: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                ForEach(opponents) { player in
                    seat(player)
                }
            }
            .padding(.vertical, 2)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
    }

    private var opponents: [Player] {
        let game = session.game
        if game.rules.isPartnership {
            return ["partner", "left", "right"].compactMap { id in
                game.players.first { $0.id == id }
            }
        }
        return game.players.filter { !$0.isHuman }
    }

    private func seat(_ player: Player) -> some View {
        let active = session.game.phase == .playing && session.game.current.id == player.id
        return Button {
            guard !player.captures.isEmpty else { return }
            capturesID = player.id
        } label: {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text(player.localizedName)
                            .font(.subheadline.weight(.semibold))
                        if player.hasTwoOfClubs {
                            Text("2♣").font(.caption2.bold())
                        }
                        if player.hasTenOfDiamonds {
                            Text("10♦").font(.caption2.bold()).foregroundStyle(.red)
                        }
                    }
                    Text(L10n.inHand(player.hand.count))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Image(systemName: "square.stack")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("\(player.captures.count)")
                    .font(.subheadline.weight(.semibold).monospacedDigit())
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .glassEffect(.regular.interactive(), in: Capsule())
            .overlay {
                if active {
                    Capsule().strokeBorder(Color.accentColor, lineWidth: 1.5)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(player.captures.isEmpty)
        .accessibilityLabel("\(player.localizedName), \(L10n.inHand(player.hand.count)), \(L10n.taken(player.captures.count))")
        .accessibilityHint(player.captures.isEmpty ? "" : L10n.capturesTitle)
    }

    private func table(cardWidth: CGFloat) -> some View {
        let game = session.game
        return Group {
            if game.table.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "square.dashed")
                        .font(.largeTitle)
                        .foregroundStyle(.white.opacity(0.75))
                    Text(L10n.emptyTable)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.75))
                }
                .frame(maxWidth: .infinity, minHeight: 180)
                .accessibilityElement(children: .combine)
            } else {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: cardWidth, maximum: cardWidth), spacing: 10)],
                    spacing: 10
                ) {
                    ForEach(game.table) { card in
                        tableCard(card, width: cardWidth)
                    }
                }
                .animation(.spring(duration: 0.4, bounce: 0.18), value: game.table)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func tableCard(_ card: Card, width: CGFloat) -> some View {
        let index = session.game.table.firstIndex(of: card) ?? 0
        let playable = session.options.contains { $0.contains(index) }
        let chosen = session.selectedOption?.contains(index) ?? false
        let hinted = session.selectedCard != nil && session.selectedOption == nil && playable
        return Button {
            session.tapTable(index)
        } label: {
            CardView(
                card: card,
                highlighted: chosen || hinted,
                dimmed: session.selectedCard != nil && !playable,
                width: width
            )
            .accessibilityHidden(true)
        }
        .buttonStyle(.plain)
        .disabled(!session.yourTurn || (session.selectedCard != nil && !playable))
        .accessibilityLabel(card.spokenName)
        .accessibilityHint(playable ? L10n.takeHint : "")
    }

    private var dock: some View {
        VStack(spacing: 10) {
            if session.you.hasTwoOfClubs || session.you.hasTenOfDiamonds {
                HStack(spacing: 8) {
                    if session.you.hasTwoOfClubs {
                        Text("2♣").font(.caption.bold())
                    }
                    if session.you.hasTenOfDiamonds {
                        Text("10♦").font(.caption.bold()).foregroundStyle(.red)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityHidden(true)
            }

            if !session.prompt.isEmpty {
                Text(session.prompt)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
            }

            if session.yourTurn, session.selectedCard != nil, session.options.count > 1 {
                ScrollView(.horizontal) {
                    GlassEffectContainer(spacing: 8) {
                        HStack(spacing: 8) {
                            ForEach(session.options, id: \.self) { option in
                                OptionChip(
                                    title: session.label(for: option),
                                    selected: session.selectedOption == option
                                ) {
                                    session.selectedOption = option
                                }
                            }
                        }
                    }
                    .padding(.vertical, 2)
                }
                .scrollIndicators(.hidden)
            }

            if session.yourTurn, session.selectedCard != nil {
                actions
            }

            hand
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private var actions: some View {
        if session.options.isEmpty {
            Button(action: session.place) {
                Label(L10n.placeOnly, systemImage: "arrow.down.to.line")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
        } else {
            Button(action: session.take) {
                Label(L10n.take, systemImage: "checkmark")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
            .disabled(session.selectedOption == nil)
        }
    }

    private var hand: some View {
        let cards = session.you.hand
        return HStack(spacing: -14) {
            ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                let count = cards.count
                let mid = Double(count - 1) / 2
                let delta = Double(index) - mid
                let selected = session.selectedCard == card
                Button {
                    session.select(card)
                } label: {
                    CardView(card: card, highlighted: selected, width: 72)
                        .accessibilityHidden(true)
                }
                .buttonStyle(.plain)
                .rotationEffect(.degrees(reduceMotion || selected ? 0 : delta * 4))
                .offset(y: (reduceMotion ? 0 : abs(delta) * 3) + (selected ? -16 : 0))
                .zIndex(selected ? 2 : 0)
                .accessibilityLabel(card.spokenName)
                .accessibilityHint(L10n.selectHint)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .padding(.top, 22)
        .padding(.bottom, 4)
        .frame(maxWidth: .infinity)
        .opacity(session.yourTurn ? 1 : 0.72)
        .allowsHitTesting(session.yourTurn)
        .animation(.spring(duration: 0.32, bounce: 0.2), value: session.selectedCard)
        .animation(.spring(duration: 0.4, bounce: 0.18), value: cards)
        .accessibilityElement(children: .contain)
    }

    private func teamName(_ team: Int) -> String {
        if session.game.rules.isPartnership {
            return team == 0 ? L10n.us : L10n.opponents
        }
        return session.game.players.first { $0.team == team }?.localizedName ?? ""
    }
}

private struct OptionChip: View {
    var title: String
    var selected: Bool
    var action: () -> Void

    var body: some View {
        Group {
            if selected {
                chip.buttonStyle(.glassProminent)
            } else {
                chip.buttonStyle(.glass)
            }
        }
    }

    private var chip: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
        }
    }
}

struct CapturesSheet: View {
    var name: String
    var cards: [Card]
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 64, maximum: 72), spacing: 12)],
                    spacing: 12
                ) {
                    ForEach(cards) { card in
                        CardView(card: card, width: 64)
                            .accessibilityLabel(card.spokenName)
                    }
                }
                .padding(20)
            }
            .navigationTitle(name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.done) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
