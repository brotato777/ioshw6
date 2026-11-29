import SwiftUI

extension Color {
    static let cream = Color(red: 1.0, green: 0.96, blue: 0.9)
    static let cocoa = Color(red: 0.42, green: 0.3, blue: 0.27)
    static let candy = Color(red: 1.0, green: 0.52, blue: 0.62)
}

/// 軟軟的膠囊按鈕，按下會縮一下
struct BouncyButtonStyle: ButtonStyle {
    var color: Color = .candy

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.title2, design: .rounded, weight: .bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 36)
            .padding(.vertical, 14)
            .background(color, in: Capsule())
            .shadow(color: color.opacity(0.4), radius: 0, y: configuration.isPressed ? 1 : 5)
            .offset(y: configuration.isPressed ? 4 : 0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// 圓形的小圖示按鈕
struct RoundIconButton: View {
    var systemName: String
    var label: String
    var action: () -> Void

    var body: some View {
        Button {
            SoundManager.shared.play(.tap)
            action()
        } label: {
            Image(systemName: systemName)
                .font(.title2.weight(.bold))
                .foregroundStyle(Color.cocoa)
                .frame(width: 58, height: 58)
                .background(.white, in: Circle())
                .shadow(color: .black.opacity(0.08), radius: 6, y: 3)
        }
        .accessibilityLabel(label)
    }
}
