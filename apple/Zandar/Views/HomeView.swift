import SwiftUI

struct RootView: View {
    var startsInGame = false

    var body: some View {
        TabView {
            Tab(L10n.tabPlay, systemImage: "suit.club.fill") {
                NavigationStack {
                    HomeView(startsInGame: startsInGame)
                }
            }
            Tab(L10n.tabGuide, systemImage: "book.closed") {
                NavigationStack {
                    HowToPlayView()
                }
            }
        }
        .tabBarMinimizeBehavior(.onScrollDown)
    }
}

struct HomeView: View {
    var startsInGame = false

    @State private var partnership = false
    @State private var target = 11
    @State private var session: GameSession?
    @State private var playing = false
    @State private var didAutoStart = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(L10n.subtitle)
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)

                hero
                    .frame(maxWidth: .infinity)
                    .accessibilityHidden(true)

                modeSection
                rulesSection
                Text(L10n.rulesNote)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 12)
            .frame(maxWidth: 680)
            .frame(maxWidth: .infinity)
        }
        .background(Color(.systemBackground))
        .tint(Color.accentColor)
        .safeAreaBar(edge: .bottom) {
            Button(action: begin) {
                Label(partnership ? L10n.startTeam : L10n.startSolo, systemImage: "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.large)
            .padding(.horizontal, 20)
            .padding(.top, 4)
            .padding(.bottom, 6)
        }
        .navigationTitle("Žandar")
        .navigationBarTitleDisplayMode(.large)
        .navigationDestination(isPresented: $playing) {
            if let session {
                TableScreen(session: session) {
                    playing = false
                    self.session?.stop()
                    self.session = nil
                }
            }
        }
        .onAppear {
            guard startsInGame, !didAutoStart else { return }
            didAutoStart = true
            begin()
        }
        .onChange(of: partnership) { _, isOn in
            target = isOn ? 21 : 11
        }
    }

    private var hero: some View {
        ZStack {
            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.14, green: 0.36, blue: 0.26),
                            Color(red: 0.06, green: 0.18, blue: 0.13),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 268, height: 124)
                .shadow(color: .black.opacity(0.12), radius: 16, y: 8)

            HStack(spacing: -26) {
                CardView(card: Card(.diamonds, .ten), width: 76)
                    .rotationEffect(.degrees(-9))
                CardView(card: Card(.clubs, .jack), width: 84)
                    .offset(y: -8)
                CardView(card: Card(.clubs, .two), width: 76)
                    .rotationEffect(.degrees(8))
            }
        }
        .frame(height: 132)
    }

    private var modeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L10n.mode)
                .font(.title3.bold())
            Picker(L10n.mode, selection: $partnership) {
                Text(L10n.solo).tag(false)
                Text(L10n.team).tag(true)
            }
            .pickerStyle(.segmented)
            Text(partnership ? L10n.teamNote : L10n.soloNote)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var rulesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(L10n.rules)
                .font(.title3.bold())
            VStack(alignment: .leading, spacing: 8) {
                Text(L10n.target)
                    .font(.subheadline.weight(.semibold))
                Picker(L10n.target, selection: $target) {
                    Text("11").tag(11)
                    Text("21").tag(21)
                }
                .pickerStyle(.segmented)
            }
        }
        .padding(16)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private func begin() {
        let rules = Rules(targetScore: target, isPartnership: partnership)
        session = GameSession(rules: rules)
        playing = true
    }
}
