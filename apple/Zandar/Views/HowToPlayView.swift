import SwiftUI

struct HowToPlayView: View {
    var body: some View {
        List {
            Section {
                Text(L10n.guideGoal)
            } header: {
                Text(L10n.guideGoalTitle)
            }

            Section {
                Text(L10n.guideFlow)
            } header: {
                Text(L10n.guideFlowTitle)
            }

            Section {
                LabeledContent(String(localized: "rank.ace", defaultValue: "Ass"), value: "1")
                LabeledContent("2–10", value: "2–10")
                LabeledContent(String(localized: "rank.king", defaultValue: "König"), value: "—")
                LabeledContent(String(localized: "rank.queen", defaultValue: "Dame"), value: "—")
                LabeledContent(String(localized: "rank.jack", defaultValue: "Bube"), value: L10n.allCards)
            } header: {
                Text(L10n.guideValuesTitle)
            }

            Section {
                Text(L10n.guideTake)
            } header: {
                Text(L10n.guideTakeTitle)
            }

            Section {
                Text(L10n.guideIron)
            } header: {
                Text(L10n.guideIronTitle)
            }

            Section {
                Text(L10n.guideSpecial)
            } header: {
                Text(L10n.guideSpecialTitle)
            }

            Section {
                LabeledContent(L10n.scoreCards, value: "+2")
                LabeledContent(L10n.scoreClubs, value: "+1")
                LabeledContent("2♣", value: "+1")
                LabeledContent("10♦", value: "+1")
                Text(L10n.guideTie)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text(L10n.guideScoreLive)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } header: {
                Text(L10n.guideScoreTitle)
            }
        }
        .navigationTitle(L10n.guideTitle)
        .navigationBarTitleDisplayMode(.large)
    }
}
