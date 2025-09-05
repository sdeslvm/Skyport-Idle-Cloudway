import SwiftUI

// MARK: - Skyport Loading Screen

struct SkyportLoadingScreen: View {
    @StateObject private var themeManager = SkyportThemeEngine.shared
    @StateObject private var audioManager = SkyportAudioManager.shared
    @StateObject private var hapticManager = SkyportHapticFeedbackManager.shared
    
    @State private var isLoading = true
    
    private var gameEndpoint: URL { URL(string: "https://skyporidcloud.com/play")! }
    
    var body: some View {
        ZStack {
            if isLoading {
                SkyportLoadingAnimationView()
                    .onAppear {
                        startLoadingSequence()
                    }
            } else {
                // Replace with your actual WebView
                SkyportWebViewContainer(url: gameEndpoint)
            }
        }
    }
    
    private func startLoadingSequence() {
        hapticManager.triggerSuccess()
        audioManager.playAmbientWind()
        
        // Simulate a delay for loading
        DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
            withAnimation(.easeInOut(duration: 0.8)) {
                isLoading = false
            }
        }
    }
}

// MARK: - Skyport Loading Animation View

struct SkyportLoadingAnimationView: View {
    @State private var animateClouds = false
    @State private var animateAirplane = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Sky background
                Color(hex: "#4CC1FF")
                    .ignoresSafeArea()

                // Parallax Clouds
                CloudsView(animate: $animateClouds)
                
                // Flying Airplane
                AirplaneView(animate: $animateAirplane)
                    .offset(y: -geo.size.height * 0.1)
                
                VStack {
                    Spacer()
                    Text("Taking Off...")
                        .font(.headline)
                        .foregroundColor(.white)
                        .opacity(animateAirplane ? 1 : 0)
                        .animation(.easeInOut(duration: 1).delay(0.5), value: animateAirplane)
                        .padding(.bottom, 50)
                }
            }
            .onAppear {
                animateClouds = true
                animateAirplane = true
            }
        }
    }
}

// MARK: - Animation Components

struct CloudsView: View {
    @Binding var animate: Bool
    
    var body: some View {
        ZStack {
            Cloud(delay: 0, speed: 20)
                .offset(x: animate ? 300 : -300, y: -150)
            Cloud(delay: 0.5, speed: 25)
                .offset(x: animate ? 300 : -300, y: -50)
            Cloud(delay: 1, speed: 18)
                .offset(x: animate ? 300 : -300, y: 50)
        }
    }
}

struct Cloud: View {
    let delay: Double
    let speed: Double
    
    var body: some View {
        Circle()
            .fill(Color.white.opacity(0.8))
            .frame(width: 120, height: 120)
            .blur(radius: 10)
            .animation(.easeInOut(duration: speed).repeatForever(autoreverses: true).delay(delay), value: UUID())
    }
}

struct AirplaneView: View {
    @Binding var animate: Bool
    
    var body: some View {
        Image(systemName: "airplane")
            .resizable()
            .scaledToFit()
            .frame(width: 80)
            .foregroundColor(.white)
            .shadow(color: .black.opacity(0.2), radius: 5, y: 10)
            .rotationEffect(.degrees(-45))
            .offset(x: animate ? 150 : -150)
            .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: animate)
    }
}

#Preview {
    SkyportLoadingScreen()
}
