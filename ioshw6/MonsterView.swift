import SwiftUI

/// 圓滾滾的小怪獸，會隨時間輕輕呼吸彈跳
struct MonsterView: View {
    var color: Color
    var mood: GameModel.Mood = .hungry
    var size: CGFloat = 200

    var body: some View {
        TimelineView(.animation) { context in
            let t = context.date.timeIntervalSinceReferenceDate
            let bob = sin(t * 3.2)
            monster
                .scaleEffect(x: 1 + bob * 0.03, y: 1 - bob * 0.03, anchor: .bottom)
        }
        .frame(width: size, height: size)
    }

    private var monster: some View {
        ZStack {
            // 耳朵
            HStack(spacing: size * 0.36) {
                Circle().fill(color).frame(width: size * 0.26)
                Circle().fill(color).frame(width: size * 0.26)
            }
            .offset(y: -size * 0.33)

            // 身體
            Ellipse()
                .fill(
                    LinearGradient(colors: [color.opacity(0.85), color], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: size, height: size * 0.82)
                .shadow(color: color.opacity(0.5), radius: 10, y: 8)

            face
                .offset(y: size * 0.02)
        }
    }

    private var face: some View {
        VStack(spacing: size * 0.06) {
            HStack(spacing: size * 0.24) {
                eye
                eye.scaleEffect(x: -1)
            }
            ZStack {
                // 腮紅
                HStack(spacing: size * 0.42) {
                    Ellipse().fill(.pink.opacity(0.35)).frame(width: size * 0.13, height: size * 0.07)
                    Ellipse().fill(.pink.opacity(0.35)).frame(width: size * 0.13, height: size * 0.07)
                }
                mouth
            }
        }
        .animation(.spring(response: 0.25, dampingFraction: 0.6), value: mood)
    }

    @ViewBuilder
    private var eye: some View {
        let ink = Color(white: 0.2)
        switch mood {
        case .hungry:
            ZStack {
                Circle().fill(ink).frame(width: size * 0.13)
                Circle().fill(.white).frame(width: size * 0.045)
                    .offset(x: -size * 0.025, y: -size * 0.025)
            }
            .frame(width: size * 0.14, height: size * 0.14)
        case .happy:
            ArcShape(bulgesUp: true)
                .stroke(ink, style: StrokeStyle(lineWidth: size * 0.03, lineCap: .round))
                .frame(width: size * 0.12, height: size * 0.05)
                .frame(width: size * 0.14, height: size * 0.14)
        case .upset:
            Capsule()
                .fill(ink)
                .frame(width: size * 0.13, height: size * 0.03)
                .rotationEffect(.degrees(18))
                .frame(width: size * 0.14, height: size * 0.14)
        }
    }

    @ViewBuilder
    private var mouth: some View {
        let ink = Color(white: 0.25)
        switch mood {
        case .hungry:
            Ellipse()
                .fill(ink)
                .frame(width: size * 0.1, height: size * 0.12)
                .overlay(alignment: .bottom) {
                    Ellipse().fill(.pink).frame(width: size * 0.06, height: size * 0.04).padding(.bottom, size * 0.01)
                }
        case .happy:
            SmileShape()
                .fill(ink)
                .frame(width: size * 0.22, height: size * 0.12)
                .overlay(alignment: .bottom) {
                    Ellipse().fill(.pink).frame(width: size * 0.1, height: size * 0.05).padding(.bottom, size * 0.012)
                }
        case .upset:
            ArcShape(bulgesUp: true)
                .stroke(ink, style: StrokeStyle(lineWidth: size * 0.03, lineCap: .round))
                .frame(width: size * 0.14, height: size * 0.05)
        }
    }
}

/// 一條弧線，用來畫瞇瞇眼與嘟嘴
private struct ArcShape: Shape {
    var bulgesUp: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let y = bulgesUp ? rect.maxY : rect.minY
        let controlY = bulgesUp ? rect.minY - rect.height : rect.maxY + rect.height
        path.move(to: CGPoint(x: rect.minX, y: y))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: y), control: CGPoint(x: rect.midX, y: controlY))
        return path
    }
}

/// 張大嘴的笑臉（上平下圓）
private struct SmileShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX, y: rect.minY),
            control: CGPoint(x: rect.midX, y: rect.maxY + rect.height)
        )
        path.closeSubpath()
        return path
    }
}

/// 小怪獸頭上的想法泡泡
struct ThoughtBubble: View {
    var food: Food

    var body: some View {
        Text(food.emoji)
            .font(.system(size: 52))
            .padding(18)
            .background(.white, in: Circle())
            .shadow(color: .black.opacity(0.08), radius: 6, y: 3)
            .overlay(alignment: .bottomLeading) {
                Circle().fill(.white).frame(width: 18).offset(x: 4, y: 14)
                    .shadow(color: .black.opacity(0.08), radius: 3, y: 2)
            }
    }
}

#Preview {
    HStack {
        MonsterView(color: GameModel.monsterColors[0], mood: .hungry, size: 110)
        MonsterView(color: GameModel.monsterColors[1], mood: .happy, size: 110)
        MonsterView(color: GameModel.monsterColors[2], mood: .upset, size: 110)
    }
}
