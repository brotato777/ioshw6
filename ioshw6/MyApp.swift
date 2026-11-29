import SwiftUI

@main struct MyApp: App {
    @State private var game = GameModel()
    @State private var settings = GameSettings()
    @State private var board = ScoreBoard()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(game)
                .environment(settings)
                .environment(board)
                .fontDesign(.rounded)
        }
    }
}
