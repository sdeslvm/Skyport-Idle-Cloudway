import SwiftUI

// MARK: - Skyport Logo Animation

struct SkyportLogoAnimation: View {
    @State private var isAnimating = false
    @State private var sunRotation: Double = 0
    @State private var cloudOffset: CGFloat = -150

    var body: some View {
        ZStack {
            // Drifting clouds
            ForEach(0..<5) { i in
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: CGFloat.random(in: 50...150), height: CGFloat.random(in: 50...150))
                    .offset(x: cloudOffset + CGFloat.random(in: -100...100), y: CGFloat.random(in: -200...200))
                    .animation(
                        Animation.linear(duration: Double.random(in: 20...40))
                            .repeatForever(autoreverses: true)
                            .delay(Double(i) * 2),
                        value: cloudOffset
                    )
            }

            VStack(spacing: 20) {
                // Sun and beams logo
                ZStack {
                    // Sunbeams
                    ForEach(0..<8) { i in
                        SunbeamShape()
                            .fill(Color.yellow.opacity(0.8))
                            .frame(width: 120, height: 120)
                            .rotationEffect(.degrees(Double(i) * 45 + sunRotation))
                    }

                    // Central Sun
                    Circle()
                        .fill(RadialGradient(colors: [.yellow, .orange], center: .center, startRadius: 10, endRadius: 40))
                        .frame(width: 80, height: 80)

                    // Airplane Icon
                    Image(systemName: "airplane")
                        .font(.largeTitle)
                        .foregroundColor(.white)
                }
                .scaleEffect(isAnimating ? 1.0 : 0.8)
                
                // App Name
                Text("Skyport Idle Cloudway")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .shadow(radius: 2)
                    .opacity(isAnimating ? 1 : 0)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5)) {
                isAnimating = true
            }
            withAnimation(.linear(duration: 30).repeatForever(autoreverses: false)) {
                sunRotation = 360
            }
            withAnimation(.linear(duration: 30).repeatForever(autoreverses: true)) {
                cloudOffset = 150
            }
        }
    }
}

// MARK: - Custom Shapes

struct SunbeamShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.midY))
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.minY),
            control: CGPoint(x: rect.maxX, y: rect.midY * 0.5)
        )
        path.addQuadCurve(
            to: CGPoint(x: rect.midX, y: rect.midY),
            control: CGPoint(x: rect.minX, y: rect.midY * 0.5)
        )
        return path
    }
}

// MARK: - Splash Screen

struct SkyportSplashScreen: View {
    @State private var showMainApp = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#87CEEB"), Color(hex: "#4682B4")],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            if !showMainApp {
                SkyportLogoAnimation()
                    .transition(.opacity)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                withAnimation(.easeInOut(duration: 1.0)) {
                    showMainApp = true
                }
            }
        }
    }
}

#Preview {
    SkyportSplashScreen()
}
