import SwiftUI
import FirebaseCore

@main
struct WalkieTalkieApp: App {
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
