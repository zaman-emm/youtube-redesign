import SwiftUI

@main
struct TubeTabsApp: App {
    var body: some Scene {
        WindowGroup { RootView() }
    }
}

struct RootView: View {
    /// `-layout current` or `-layout redesign` picks the layout to start on.
    @State private var layout = UserDefaults.standard.string(forKey: "layout").flatMap(Layout.init) ?? .redesign

    var body: some View {
        Group {
            switch layout {
            case .current: CurrentRoot(layout: $layout)
            case .redesign: RedesignRoot(layout: $layout)
            }
        }
        .preferredColorScheme(.dark)
    }
}
