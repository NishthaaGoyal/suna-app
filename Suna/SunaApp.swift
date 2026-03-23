import SwiftUI

@main
struct SunaApp: App {
    @State private var hasEnteredGarden = false

    var body: some Scene {
        WindowGroup {
            ZStack {
                ZenGardenView()
                    .opacity(hasEnteredGarden ? 1 : 0)

                if !hasEnteredGarden {
                    LaunchView {
                        withAnimation(.easeInOut(duration: 1.2)) {
                            hasEnteredGarden = true
                        }
                    }
                    .transition(.opacity)
                }
            }
            .ignoresSafeArea()
            .preferredColorScheme(.light)
            .statusBarHidden(true)
        }
    }
}
