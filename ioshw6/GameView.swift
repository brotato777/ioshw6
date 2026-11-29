import SwiftUI

/// 遊戲畫面（以 fullScreenCover 呈現）
struct GameView: View {
    @Environment(GameModel.self) private var game
    @Environment(GameSettings.self) private var settings
    @Environment(ScoreBoard.self) private var board
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.cream.ignoresSafeArea()

            VStack(spacing: 16) {
                header
                Spacer()
                monsterArea
                Spacer()
                foodGrid
            }
            .padding()
            .opacity(game.phase == .over ? 0.3 : 1)
            .blur(radius: game.phase == .over ? 4 : 0)

            if case .countdown(let n) = game.phase {
                Text("\(n)")
                    .font(.system(size: 120, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.candy)
                    .id(n)
                    .transition(.scale(scale: 2).combined(with: .opacity))
                    // 放在想法泡泡的位置，不要蓋住小怪獸的臉
                    .offset(y: -190)
            }

            if game.phase == .over {
                GameOverCard(
                    onReplay: { game.start(settings: settings, board: board) },
                    onHome: { close() }
                )
                .transition(.scale(scale: 0.6).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: game.phase)
        .task { game.start(settings: settings, board: board) }
        .onDisappear { game.stop() }
    }

    // MARK: - 上方：關閉、分數、時間條

    private var header: some View {
        VStack(spacing: 12) {
            ZStack {
                Text("\(game.score)")
                    .font(.system(size: 48, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.cocoa)
                    .contentTransition(.numericText(value: Double(game.score)))
                    .animation(.snappy, value: game.score)

                HStack {
                    Button {
                        close()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.headline.weight(.bold))
                            .foregroundStyle(Color.cocoa.opacity(0.6))
                            .frame(width: 40, height: 40)
                            .background(.white, in: Circle())
                    }
                    .accessibilityLabel("離開")
                    Spacer()
                    if game.combo >= 2 {
                        Text("連擊 ×\(game.combo)")
                            .font(.system(.headline, design: .rounded, weight: .bold))
                            .foregroundStyle(Color.candy)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
                .animation(.spring, value: game.combo >= 2)
            }

            TimeBar(progress: game.timeLeft / game.totalTime)
        }
    }

    // MARK: - 中間：小怪獸與想法泡泡

    private var monsterArea: some View {
        VStack(spacing: 4) {
            ThoughtBubble(food: game.wanted)
                .offset(x: 50)
                .opacity(game.phase == .playing ? 1 : 0)

            ZStack {
                MonsterView(color: game.monsterColor, mood: game.mood, size: 200)
                    .id(game.monsterID)
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.3).combined(with: .opacity),
                        removal: .scale(scale: 1.2).combined(with: .opacity)
                    ))
                    .keyframeAnimator(initialValue: 0.0, trigger: game.mistakes) { content, x in
                        content.offset(x: x)
                    } keyframes: { _ in
                        KeyframeTrack {
                            CubicKeyframe(-14, duration: 0.06)
                            CubicKeyframe(14, duration: 0.08)
                            CubicKeyframe(-8, duration: 0.08)
                            CubicKeyframe(0, duration: 0.08)
                        }
                    }

                // 得分飄字
                Text("+\(game.lastGain)")
                    .font(.system(size: 36, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.candy)
                    .keyframeAnimator(initialValue: FloatUp(), trigger: game.gainID) { content, value in
                        content
                            .offset(y: value.y)
                            .opacity(value.opacity)
                    } keyframes: { _ in
                        KeyframeTrack(\.y) {
                            LinearKeyframe(-40, duration: 0.01)
                            CubicKeyframe(-110, duration: 0.6)
                        }
                        KeyframeTrack(\.opacity) {
                            LinearKeyframe(1, duration: 0.01)
                            LinearKeyframe(1, duration: 0.3)
                            LinearKeyframe(0, duration: 0.3)
                        }
                    }
                    .allowsHitTesting(false)
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.65), value: game.monsterID)
    }

    // MARK: - 下方：食物按鈕

    private var foodGrid: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 14), count: game.choices.count == 4 ? 2 : 3)
        return LazyVGrid(columns: columns, spacing: 14) {
            ForEach(game.choices) { food in
                Button {
                    game.feed(food)
                } label: {
                    Text(food.emoji)
                        .font(.system(size: 44))
                        .frame(maxWidth: .infinity)
                        .frame(height: 78)
                }
                .buttonStyle(FoodButtonStyle())
                .accessibilityLabel(String(describing: food))
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.75), value: game.choices)
        .disabled(game.phase != .playing)
        .padding(.bottom, 8)
    }

    private func close() {
        game.stop()
        dismiss()
    }
}

private struct FloatUp {
    var y: Double = 0
    var opacity: Double = 0
}

private struct FoodButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(.white, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: .black.opacity(0.07), radius: 0, y: configuration.isPressed ? 1 : 4)
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.2, dampingFraction: 0.5), value: configuration.isPressed)
    }
}

/// 剩餘時間進度條，快沒時間時變紅
private struct TimeBar: View {
    var progress: Double

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(.white)
                Capsule()
                    .fill(progress < 0.2 ? Color.red.opacity(0.75) : Color.candy)
                    .frame(width: proxy.size.width * max(0, min(1, progress)))
                    .animation(.linear(duration: 0.1), value: progress)
            }
        }
        .frame(height: 14)
    }
}

/// 遊戲結束卡片
private struct GameOverCard: View {
    @Environment(GameModel.self) private var game
    var onReplay: () -> Void
    var onHome: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Text("時間到！")
                .font(.system(.title, design: .rounded, weight: .heavy))
                .foregroundStyle(Color.cocoa)

            MonsterView(color: game.monsterColor, mood: .happy, size: 110)

            Text("\(game.score)")
                .font(.system(size: 64, weight: .heavy, design: .rounded))
                .foregroundStyle(Color.candy)

            if game.isNewRecord {
                Label("新紀錄", systemImage: "crown.fill")
                    .font(.system(.headline, design: .rounded, weight: .bold))
                    .foregroundStyle(.orange)
                    .symbolEffect(.bounce, options: .repeat(2))
            }

            Text("最高連擊 \(game.bestCombo)")
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .foregroundStyle(Color.cocoa.opacity(0.6))

            Button("再玩一次") {
                SoundManager.shared.play(.tap)
                onReplay()
            }
            .buttonStyle(BouncyButtonStyle())

            Button("回首頁") {
                SoundManager.shared.play(.tap)
                onHome()
            }
            .font(.system(.headline, design: .rounded))
            .foregroundStyle(Color.cocoa.opacity(0.7))
        }
        .padding(32)
        .background(.white, in: RoundedRectangle(cornerRadius: 36, style: .continuous))
        .shadow(color: .black.opacity(0.1), radius: 20, y: 10)
        .padding(32)
    }
}

#Preview {
    GameView()
        .environment(GameSettings())
        .environment(ScoreBoard())
        .environment(GameModel())
}
