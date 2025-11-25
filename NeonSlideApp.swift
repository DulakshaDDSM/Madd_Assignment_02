import SwiftUI

@main
struct NeonSlideApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                MenuView()
            }
            .preferredColorScheme(.dark)
        }
    }
}
