import Foundation
import SwiftUI

struct SkyportInitialView: View {
    @StateObject private var themeManager = SkyportThemeEngine.shared
    @StateObject private var audioManager = SkyportAudioManager.shared
    @StateObject private var hapticManager = SkyportHapticFeedbackManager.shared
    
    private var skyportGameEndpoint: URL { URL(string: "https://skyporidcloud.com/play")! }

    var body: some View {
        ZStack {
            // New sky-themed background
            Color(hex: "#4CC1FF")
                .ignoresSafeArea()
            
            SkyportLoadingScreen()
        }
        .onAppear {
            hapticManager.triggerSuccess()
        }
    }
}

#Preview {
    SkyportInitialView()
}
