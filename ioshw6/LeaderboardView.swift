import SwiftUI

/// 排行榜（前 10 名）
struct LeaderboardView: View {
    @Environment(ScoreBoard.self) private var board
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if board.records.isEmpty {
                    ContentUnavailableView("還沒有紀錄", systemImage: "trophy", description: Text("快去餵小怪獸吧！"))
                } else {
                    List(Array(board.records.enumerated()), id: \.element.id) { index, record in
                        HStack(spacing: 14) {
                            Text(rankLabel(index))
                                .font(.system(.title3, design: .rounded, weight: .bold))
                                .foregroundStyle(Color.cocoa.opacity(0.6))
                                .frame(width: 40)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(record.score) 分")
                                    .font(.system(.title3, design: .rounded, weight: .bold))
                                    .foregroundStyle(Color.cocoa)
                                Text(record.date.formatted(.dateTime.month().day().hour().minute().locale(Locale(identifier: "zh-Hant-TW"))))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(record.difficulty.title)
                                .font(.system(.caption, design: .rounded, weight: .bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.candy.opacity(0.8), in: Capsule())
                        }
                        .listRowBackground(Color.white)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Color.cream.ignoresSafeArea())
            .navigationTitle("排行榜")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成", systemImage: "checkmark") { dismiss() }
                }
            }
        }
        .tint(Color.candy)
    }

    private func rankLabel(_ index: Int) -> String {
        switch index {
        case 0: "🥇"
        case 1: "🥈"
        case 2: "🥉"
        default: "\(index + 1)"
        }
    }
}

#Preview {
    LeaderboardView()
        .environment(ScoreBoard())
}
