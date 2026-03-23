import SwiftUI

struct LaunchView: View {
    let onEnter: () -> Void

    @State private var titleOpacity: Double = 0
    @State private var subtitleOpacity: Double = 0
    @State private var hintOpacity: Double = 0

    private let sandLight = Color(red: 0.96, green: 0.93, blue: 0.87)
    private let sandDark  = Color(red: 0.87, green: 0.82, blue: 0.73)
    private let inkColor  = Color(red: 0.35, green: 0.30, blue: 0.25)

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [sandLight, sandDark],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 16) {
                Spacer()

                Text("Zen Sand")
                    .font(.system(size: 48, weight: .thin, design: .serif))
                    .foregroundColor(inkColor)
                    .opacity(titleOpacity)

                Text("Draw. Let go. Begin again.")
                    .font(.system(size: 18, weight: .light, design: .serif))
                    .foregroundColor(inkColor.opacity(0.7))
                    .opacity(subtitleOpacity)

                Spacer()

                Text("Tap anywhere to enter")
                    .font(.system(size: 14, weight: .light, design: .default))
                    .foregroundColor(inkColor.opacity(0.4))
                    .opacity(hintOpacity)
                    .padding(.bottom, 60)
            }
        }
        .onTapGesture {
            onEnter()
        }
        .onAppear {
            withAnimation(.easeIn(duration: 1.5)) {
                titleOpacity = 1
            }
            withAnimation(.easeIn(duration: 1.5).delay(0.8)) {
                subtitleOpacity = 1
            }
            withAnimation(.easeIn(duration: 1.0).delay(2.0)) {
                hintOpacity = 1
            }
        }
    }
}
