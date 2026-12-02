import SwiftUI

@main
struct TaskTrackWatchApp: App {
    private let container = Result { try AppContainer.live() }

    var body: some Scene {
        WindowGroup {
            switch container {
            case .success(let container):
                ContentView(factory: ViewModelFactory(container: container))
            case .failure(let error):
                StartupErrorView(message: error.localizedDescription)
            }
        }
    }
}
