import SwiftUI

/// 教學頁（翻頁式）
struct TutorialView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var page = 0

    private let steps: [(mood: GameModel.Mood, food: Food?, text: String)] = [
        (.hungry, .donut, "小怪獸肚子餓了\n看看牠想吃什麼"),
        (.happy, nil, "點下對的食物餵牠\n連續答對分數更多"),
        (.upset, nil, "餵錯會扣 2 秒\n時間內餵越多越好"),
    ]

    var body: some View {
        VStack(spacing: 24) {
            TabView(selection: $page) {
                ForEach(steps.indices, id: \.self) { index in
                    let step = steps[index]
                    VStack(spacing: 16) {
                        Spacer()
                        if let food = step.food {
                            ThoughtBubble(food: food).offset(x: 40)
                        }
                        MonsterView(color: GameModel.monsterColors[index + 1], mood: step.mood, size: 170)
                        Text(step.text)
                            .font(.system(.title2, design: .rounded, weight: .bold))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Color.cocoa)
                            .padding(.top, 20)
                        Spacer()
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            Button(page == steps.count - 1 ? "知道了" : "下一步") {
                SoundManager.shared.play(.tap)
                if page == steps.count - 1 {
                    dismiss()
                } else {
                    withAnimation { page += 1 }
                }
            }
            .buttonStyle(BouncyButtonStyle())
            .padding(.bottom, 24)
        }
        .background(Color.cream.ignoresSafeArea())
    }
}

#Preview {
    TutorialView()
}
