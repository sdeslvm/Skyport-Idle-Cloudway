import SwiftUI
import UIKit

// MARK: - Skyport Animation Engine

class SkyportAnimationEngine {
    static let shared = SkyportAnimationEngine()

    private init() {}

    func createShimmerEffect() -> Animation {
        return Animation.easeInOut(duration: 1.8).repeatForever(autoreverses: true)
    }

    func createGlimmerEffect() -> Animation {
        return Animation.linear(duration: 3.0).repeatForever(autoreverses: false)
    }

    func createPulseEffect() -> Animation {
        return Animation.easeInOut(duration: 1.7).repeatForever(autoreverses: true)
    }
}

// MARK: - Particle System

struct SkyportParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var opacity: Double
    var scale: CGFloat
}

class SkyportParticleSystem: ObservableObject {
    @Published var particles: [SkyportParticle] = []

    func generateParticles(count: Int, in size: CGSize) {
        particles = (0..<count).map { _ in
            SkyportParticle(
                x: CGFloat.random(in: 0...size.width),
                y: CGFloat.random(in: 0...size.height),
                opacity: Double.random(in: 0.3...0.9),
                scale: CGFloat.random(in: 0.5...1.5)
            )
        }
    }

    func updateParticles() {
        for i in 0..<particles.count {
            particles[i].x += CGFloat.random(in: -1...1)
            particles[i].y += CGFloat.random(in: -1...1)
            particles[i].opacity -= 0.01
            if particles[i].opacity < 0 {
                particles[i].opacity = 0
            }
        }
    }
}

// MARK: - Transition Effect

struct SkyportTransitionEffect: ViewModifier {
    let isActive: Bool

    func body(content: Content) -> some View {
        content
            .scaleEffect(isActive ? 1.0 : 0.9)
            .opacity(isActive ? 1.0 : 0.8)
            .animation(SkyportAnimationEngine.shared.createShimmerEffect(), value: isActive)
    }
}
