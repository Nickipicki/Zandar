import SwiftUI

struct CardView: View {
    var card: Card?
    var faceDown = false
    var highlighted = false
    var dimmed = false
    var width: CGFloat = 68

    private var height: CGFloat { width * 1.42 }
    private var radius: CGFloat { width * 0.14 }

    var body: some View {
        ZStack {
            if faceDown || card == nil {
                back
            } else if let card {
                face(card)
            }
        }
        .frame(width: width, height: height)
        .opacity(dimmed ? 0.42 : 1)
        .scaleEffect(highlighted ? 1.045 : 1)
        .shadow(color: .black.opacity(dimmed ? 0.05 : 0.22), radius: highlighted ? 10 : 5, y: 3)
        .animation(.spring(duration: 0.28, bounce: 0.22), value: highlighted)
        .animation(.easeOut(duration: 0.2), value: dimmed)
    }

    private var back: some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color(red: 0.55, green: 0.16, blue: 0.22),
                        Color(red: 0.36, green: 0.09, blue: 0.14),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay {
                RoundedRectangle(cornerRadius: radius - 3, style: .continuous)
                    .strokeBorder(.white.opacity(0.45), lineWidth: 1)
                    .padding(width * 0.07)
            }
            .overlay {
                Image(systemName: "suit.club.fill")
                    .font(.system(size: width * 0.28))
                    .foregroundStyle(.white.opacity(0.9))
            }
    }

    private func face(_ card: Card) -> some View {
        let ink = card.suit.isRed
            ? Color(red: 0.78, green: 0.13, blue: 0.18)
            : Color(red: 0.12, green: 0.12, blue: 0.14)
        return RoundedRectangle(cornerRadius: radius, style: .continuous)
            .fill(Color(red: 0.99, green: 0.98, blue: 0.96))
            .overlay {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(border(for: card), lineWidth: highlighted ? 2.5 : 1)
            }
            .overlay(alignment: .topLeading) {
                corner(card, ink: ink)
                    .padding(width * 0.07)
            }
            .overlay(alignment: .bottomTrailing) {
                corner(card, ink: ink)
                    .rotationEffect(.degrees(180))
                    .padding(width * 0.07)
            }
            .overlay {
                center(card, ink: ink)
                    .padding(.horizontal, width * 0.16)
            }
    }

    private func border(for card: Card) -> Color {
        if highlighted { return Color.accentColor }
        if card.isSpecial { return Color(red: 0.72, green: 0.56, blue: 0.22) }
        return Color.black.opacity(0.08)
    }

    private func corner(_ card: Card, ink: Color) -> some View {
        VStack(alignment: .leading, spacing: -1) {
            Text(card.rank.face)
                .font(.system(size: card.rank.face.count > 1 ? width * 0.15 : width * 0.2, weight: .semibold, design: .serif))
            Text(card.suit.symbol)
                .font(.system(size: width * 0.13))
        }
        .foregroundStyle(ink)
        .minimumScaleFactor(0.7)
        .lineLimit(1)
    }

    @ViewBuilder
    private func center(_ card: Card, ink: Color) -> some View {
        if card.rank.isFace {
            VStack(spacing: 2) {
                Text(card.rank.face)
                    .font(.system(size: width * 0.4, weight: .semibold, design: .serif))
                Text(card.suit.symbol)
                    .font(.system(size: width * 0.16))
            }
            .foregroundStyle(ink)
            .padding(width * 0.08)
            .overlay {
                RoundedRectangle(cornerRadius: radius * 0.6, style: .continuous)
                    .strokeBorder(ink.opacity(0.85), lineWidth: 1)
            }
        } else {
            GeometryReader { geo in
                let pipSize = width * (card.rank.rawValue >= 8 ? 0.145 : 0.18)
                ForEach(Array(pips(card.rank).enumerated()), id: \.offset) { _, pip in
                    Text(card.suit.symbol)
                        .font(.system(size: card.rank == .ace ? width * 0.42 : pipSize))
                        .foregroundStyle(ink)
                        .rotationEffect(.degrees(pip.flipped ? 180 : 0))
                        .position(x: geo.size.width * pip.x, y: geo.size.height * pip.y)
                }
            }
        }
    }

    private func pips(_ rank: Rank) -> [(x: CGFloat, y: CGFloat, flipped: Bool)] {
        let t: CGFloat = 0.18
        let u: CGFloat = 0.36
        let m: CGFloat = 0.50
        let l: CGFloat = 0.64
        let b: CGFloat = 0.82
        let x0: CGFloat = 0.28
        let x1: CGFloat = 0.72
        let c: CGFloat = 0.50
        switch rank {
        case .ace:
            return [(c, m, false)]
        case .two:
            return [(c, t, false), (c, b, true)]
        case .three:
            return [(c, t, false), (c, m, false), (c, b, true)]
        case .four:
            return [(x0, t, false), (x1, t, false), (x0, b, true), (x1, b, true)]
        case .five:
            return [(x0, t, false), (x1, t, false), (c, m, false), (x0, b, true), (x1, b, true)]
        case .six:
            return [(x0, t, false), (x1, t, false), (x0, m, false), (x1, m, false), (x0, b, true), (x1, b, true)]
        case .seven:
            return [(x0, t, false), (x1, t, false), (c, 0.36, false), (x0, m, false), (x1, m, false), (x0, b, true), (x1, b, true)]
        case .eight:
            return [(x0, t, false), (x1, t, false), (x0, u, false), (x1, u, false), (x0, l, true), (x1, l, true), (x0, b, true), (x1, b, true)]
        case .nine:
            return [(x0, t, false), (x1, t, false), (x0, u, false), (x1, u, false), (c, m, false), (x0, l, true), (x1, l, true), (x0, b, true), (x1, b, true)]
        case .ten:
            return [(x0, t, false), (x1, t, false), (c, 0.30, false), (x0, 0.42, false), (x1, 0.42, false), (x0, 0.58, true), (x1, 0.58, true), (c, 0.70, true), (x0, b, true), (x1, b, true)]
        default:
            return []
        }
    }
}
