import SwiftUI

struct ContentView: View {
    let factory: ViewModelFactory

    @State private var router = AppRouter()
    @Environment(\.ttTheme) private var theme
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        NavigationStack(path: $router.path) {
            HomeView()
                .navigationDestination(for: AppRoute.self) { route in
                    RouteDestination(route: route, factory: factory)
                }
        }
        .containerBackground(theme.palette(for: colorScheme).primary.gradient, for: .navigation)
        .environment(router)
        .task { await factory.ensureDefaultProject() }
    }
}

#Preview {
    ContentView(factory: .preview())
}
