import Foundation

enum L10n {
    static var subtitle: String { String(localized: "home.subtitle", defaultValue: "Das klassische Balkan-Kartenspiel") }
    static var mode: String { String(localized: "home.mode", defaultValue: "Modus") }
    static var solo: String { String(localized: "home.mode.solo", defaultValue: "Gegen die KI") }
    static var team: String { String(localized: "home.mode.team", defaultValue: "Partnerschaft") }
    static var soloNote: String { String(localized: "home.mode.solo.note", defaultValue: "Ein Gegner. Wer zuerst das Ziel erreicht, gewinnt.") }
    static var teamNote: String { String(localized: "home.mode.team.note", defaultValue: "Du und dein Partner gegen zwei Gegner. Punkte gelten fürs Team.") }
    static var rules: String { String(localized: "home.rules", defaultValue: "Partie") }
    static var target: String { String(localized: "home.target", defaultValue: "Ziel") }
    static var sums: String { String(localized: "home.sums", defaultValue: "Summen erlauben") }
    static var jack: String { String(localized: "home.jack", defaultValue: "Bube räumt den Tisch ab") }
    static var rulesNote: String { String(localized: "home.rules.note", defaultValue: "Kann eine Karte nehmen, muss sie nehmen. Der Bube räumt den Tisch ab. König und Dame nehmen nur ihresgleichen.") }
    static var startSolo: String { String(localized: "home.start.solo", defaultValue: "Gegen die KI spielen") }
    static var startTeam: String { String(localized: "home.start.team", defaultValue: "Partnerschaft starten") }
    static var tabPlay: String { String(localized: "tab.play", defaultValue: "Spielen") }
    static var tabGuide: String { String(localized: "tab.guide", defaultValue: "Anleitung") }

    static var guideTitle: String { String(localized: "guide.title", defaultValue: "Anleitung") }
    static var guideGoalTitle: String { String(localized: "guide.goal.title", defaultValue: "Ziel") }
    static var guideGoal: String { String(localized: "guide.goal.body", defaultValue: "Žandari wird zu zweit oder zu viert gespielt. Pro Zug eine Karte. Wer zuerst 11 Punkte hat, gewinnt — oder 21, wenn ihr euch darauf einigt. Punkte zählen sofort, auch mitten in der Runde.") }
    static var guideValuesTitle: String { String(localized: "guide.values.title", defaultValue: "Augen") }
    static var guideTakeTitle: String { String(localized: "guide.take.title", defaultValue: "Nehmen") }
    static var guideTake: String { String(localized: "guide.take.body", defaultValue: "Gleicher Rang nimmt alle Tischkarten dieses Rangs. Eine Zahlkarte oder ein Ass nimmt auch zwei oder mehr Karten, deren Augen zusammen den Wert ergeben. Das Ass zählt als 1. König und Dame haben keinen Zahlwert.") }
    static var guideIronTitle: String { String(localized: "guide.iron.title", defaultValue: "Eiserne Regel") }
    static var guideIron: String { String(localized: "guide.iron.body", defaultValue: "Kann die Karte, die du spielst, etwas nehmen, musst du nehmen. Ablegen darfst du nur, wenn sie nichts holen kann.") }
    static var guideSpecialTitle: String { String(localized: "guide.special.title", defaultValue: "Spezialkarten") }
    static var guideSpecial: String { String(localized: "guide.special.body", defaultValue: "Der Bube ist der Žandar und nimmt alles vom Tisch. Auf einen leeren Tisch gespielt ist er osušen — vertrocknet, und bleibt liegen. Ein König nimmt nur Könige, eine Dame nur Damen.") }
    static var guideScoreTitle: String { String(localized: "guide.score.title", defaultValue: "Punkte") }
    static var guideScoreLive: String { String(localized: "guide.score.live", defaultValue: "Die 2♣ und die 10♦ zählen im Moment des Nehmens. Die meisten Karten und die meisten Kreuze zählen, sobald der Vorsprung nicht mehr einzuholen ist. Am Rundenende nimmt, wer zuletzt genommen hat, die restlichen Tischkarten.") }
    static var guideFlowTitle: String { String(localized: "guide.flow.title", defaultValue: "Austeilen") }
    static var guideFlow: String { String(localized: "guide.flow.body", defaultValue: "52 Karten. Nur beim ersten Geben liegen 4 Karten offen auf dem Tisch, jeder bekommt 4 auf die Hand. Sind die Hände leer, gibt es wieder 4 Karten. Der Tisch bleibt liegen, bis der Stapel leer ist und alles gespielt wurde.") }
    static var guideTie: String { String(localized: "guide.tie", defaultValue: "Bei Gleichstand gibt es für diese Wertung keine Punkte.") }
    static var scoreCards: String { String(localized: "score.cards", defaultValue: "Meiste Karten") }
    static var scoreClubs: String { String(localized: "score.clubs", defaultValue: "Meiste Kreuze") }
    static var scoreTwo: String { String(localized: "score.two", defaultValue: "2 Kreuz") }
    static var scoreTen: String { String(localized: "score.ten", defaultValue: "10 Karo") }

    static var close: String { String(localized: "table.close", defaultValue: "Schließen") }
    static var endTitle: String { String(localized: "table.end.title", defaultValue: "Spiel beenden?") }
    static var endMessage: String { String(localized: "table.end.message", defaultValue: "Der aktuelle Stand geht verloren.") }
    static var stay: String { String(localized: "table.end.stay", defaultValue: "Weiter spielen") }
    static var leave: String { String(localized: "table.end.leave", defaultValue: "Beenden") }
    static var emptyTable: String { String(localized: "table.empty", defaultValue: "Tisch ist leer") }
    static var chooseCard: String { String(localized: "table.prompt", defaultValue: "Wähle eine Karte") }
    static var chooseCapture: String { String(localized: "table.pick", defaultValue: "Wähle, was du nimmst") }
    static var place: String { String(localized: "table.place", defaultValue: "Legen") }
    static var placeOnly: String { String(localized: "table.place.only", defaultValue: "Auf den Tisch legen") }
    static var take: String { String(localized: "table.take", defaultValue: "Nehmen") }
    static var allCards: String { String(localized: "table.all", defaultValue: "Alle Karten") }
    static var yourTurn: String { String(localized: "table.yourTurn", defaultValue: "Dein Zug") }

    static var dealSection: String { String(localized: "score.section.deal", defaultValue: "Dieses Blatt") }
    static var totalSection: String { String(localized: "score.section.total", defaultValue: "Stand") }
    static var dealTitle: String { String(localized: "score.title.deal", defaultValue: "Blatt beendet") }
    static var gameTitle: String { String(localized: "score.title.game", defaultValue: "Partie") }
    static var nextDeal: String { String(localized: "score.next", defaultValue: "Nächstes Blatt") }
    static var newGame: String { String(localized: "score.new", defaultValue: "Neues Spiel") }
    static var done: String { String(localized: "score.done", defaultValue: "Fertig") }
    static var tie: String { String(localized: "score.tie", defaultValue: "Gleichstand") }
    static var pending: String { String(localized: "score.pending", defaultValue: "Noch offen") }
    static var us: String { String(localized: "team.us", defaultValue: "Wir") }
    static var yourTeam: String { String(localized: "team.yours", defaultValue: "Dein Team") }
    static var opponents: String { String(localized: "team.opponents", defaultValue: "Gegner") }
    static var resultYou: String { String(localized: "result.you", defaultValue: "Du hast gewonnen") }
    static var resultAI: String { String(localized: "result.ai", defaultValue: "Die KI hat gewonnen") }
    static var resultTeam: String { String(localized: "result.team", defaultValue: "Dein Team hat gewonnen") }
    static var resultOpponents: String { String(localized: "result.opponents", defaultValue: "Die Gegner haben gewonnen") }
    static var resultDraw: String { String(localized: "result.draw", defaultValue: "Unentschieden") }
    static var capturesTitle: String { String(localized: "captures.title", defaultValue: "Genommene Karten") }
    static var selectHint: String { String(localized: "a11y.select", defaultValue: "Auswählen") }
    static var takeHint: String { String(localized: "a11y.take", defaultValue: "Zum Nehmen auswählen") }

    static func target(_ value: Int) -> String {
        String(localized: "score.target", defaultValue: "Ziel \(String(value))")
    }

    static func waiting(_ name: String) -> String {
        String(localized: "table.waiting", defaultValue: "\(name) ist am Zug")
    }

    static func dried(_ name: String) -> String {
        String(localized: "announce.dried", defaultValue: "\(name) spielt den Buben — osušen")
    }

    static func placed(_ name: String, _ card: String) -> String {
        String(localized: "announce.place", defaultValue: "\(name) legt \(card) auf den Tisch")
    }

    static func swept(_ name: String) -> String {
        String(localized: "announce.sweep", defaultValue: "\(name) räumt den Tisch ab")
    }

    static func takes(_ name: String, _ detail: String) -> String {
        String(localized: "announce.takes", defaultValue: "\(name) nimmt \(detail)")
    }

    static func points(_ name: String, _ value: Int) -> String {
        String(localized: "a11y.score", defaultValue: "\(name), \(String(value)) Punkte")
    }

    static func stock(_ value: Int) -> String {
        String(localized: "a11y.stock", defaultValue: "Stapel, \(String(value)) Karten")
    }

    static func inHand(_ value: Int) -> String {
        String(localized: "a11y.hand", defaultValue: "\(String(value)) auf der Hand")
    }

    static func taken(_ value: Int) -> String {
        String(localized: "a11y.taken", defaultValue: "\(String(value)) genommen")
    }
}
