import SwiftUI

/// 首頁
struct ContentView: View {
    enum Page: String, Identifiable {
        case tutorial, leaderboard, settings
        var id: String { rawValue }
    }

    @Environment(ScoreBoard.self) private var board
    @AppStorage("hasSeenTutorial") private var hasSeenTutorial = false
    @State private var page: Page?
    @State private var isPlaying = false
    @State private var mood: GameModel.Mood = .hungry

    var body: some View {
        ZStack {
            Color.cream.ignoresSafeArea()

            VStack(spacing: 28) {
                Spacer()

                Text("嗷嗚小怪獸")
                    .font(.system(size: 44, weight: .heavy, design: .rounded))
                    .foregroundStyle(Color.cocoa)

                MonsterView(color: GameModel.monsterColors[0], mood: mood, size: 210)
                    .onTapGesture { poke() }
                    .padding(.vertical, 12)

                if board.best > 0 {
                    Label("\(board.best)", systemImage: "crown.fill")
                        .font(.system(.title3, design: .rounded, weight: .bold))
                        .foregroundStyle(Color.cocoa.opacity(0.7))
                }

                Spacer()

                Button("開始") {
                    SoundManager.shared.play(.tap)
                    isPlaying = true
                }
                .buttonStyle(BouncyButtonStyle())

                HStack(spacing: 28) {
                    RoundIconButton(systemName: "questionmark", label: "教學") { page = .tutorial }
                    RoundIconButton(systemName: "trophy.fill", label: "排行榜") { page = .leaderboard }
                    RoundIconButton(systemName: "gearshape.fill", label: "設定") { page = .settings }
                }
                .padding(.bottom, 24)
            }
        }
        .sheet(item: $page) { page in
            switch page {
            case .tutorial: TutorialView()
            case .leaderboard: LeaderboardView()
            case .settings: SettingsView()
            }
        }
        .fullScreenCover(isPresented: $isPlaying) {
            GameView()
        }
        .onAppear {
            if !hasSeenTutorial {
                hasSeenTutorial = true
                page = .tutorial
            }
        }
    }

    /// 戳一下首頁的小怪獸，牠會開心一下
    private func poke() {
        SoundManager.shared.play(.eat)
        mood = .happy
        Task {
            try? await Task.sleep(for: .milliseconds(600))
            mood = .hungry
        }
    }
}

#Preview {
    ContentView()
        .environment(GameSettings())
        .environment(ScoreBoard())
        .environment(GameModel())
}
