import Foundation
import AVFoundation
import UIKit

// MARK: - Crystal Audio Manager Implementation for CrystalDrop Dropfall

class SkyportAudioManager: NSObject, ObservableObject {
    static let shared = SkyportAudioManager()

    @Published var isMuted: Bool = false
    @Published var volume: Float = 1.0
    @Published var isAudioSessionActive: Bool = false

    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?

    private let userDefaults = UserDefaults.standard

    override init() {
        super.init()
        setupAudioSession()
        loadAudioSettings()
    }

    private func setupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default, options: [.allowBluetooth])
            try audioSession.setActive(true)
            isAudioSessionActive = true
            setupAudioEngine()
        } catch {
            print("Failed to setup audio session: \(error)")
            isAudioSessionActive = false
        }
    }

    private func setupAudioEngine() {
        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()

        guard let engine = audioEngine, let player = playerNode else { return }

        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: nil)

        do {
            try engine.start()
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }

    private func loadAudioSettings() {
        isMuted = userDefaults.bool(forKey: "SkyportAudioMuted")
        volume = userDefaults.float(forKey: "SkyportAudioVolume")
        if volume == 0 { volume = 1.0 }
    }

    func saveAudioSettings() {
        userDefaults.set(isMuted, forKey: "SkyportAudioMuted")
        userDefaults.set(volume, forKey: "SkyportAudioVolume")
    }

    func playWindChime() {
        guard !isMuted, isAudioSessionActive else { return }
        generateTone(frequency: 880.0, duration: 0.5)
    }

    func playAmbientWind() {
        guard !isMuted, isAudioSessionActive else { return }
        generateAmbientNoise(duration: 5.0)
    }

    private func generateTone(frequency: Float, duration: Float) {
        guard let engine = audioEngine, let player = playerNode else { return }
        let sampleRate = Float(engine.mainMixerNode.outputFormat(forBus: 0).sampleRate)
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: engine.mainMixerNode.outputFormat(forBus: 0), frameCapacity: frameCount) else { return }
        buffer.frameLength = frameCount

        let channels = Int(buffer.format.channelCount)
        for channel in 0..<channels {
            let channelData = buffer.floatChannelData![channel]
            for frame in 0..<Int(buffer.frameLength) {
                let time = Float(frame) / sampleRate
                let amplitude = sin(2.0 * .pi * frequency * time) * volume * 0.3
                channelData[frame] = amplitude * exp(-time * 4.0) // Softer, airy decay
            }
        }

        player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        if !player.isPlaying { player.play() }
    }

    private func generateAmbientNoise(duration: Float) {
        guard let engine = audioEngine, let player = playerNode else { return }
        let sampleRate = Float(engine.mainMixerNode.outputFormat(forBus: 0).sampleRate)
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: engine.mainMixerNode.outputFormat(forBus: 0), frameCapacity: frameCount) else { return }
        buffer.frameLength = frameCount

        let channels = Int(buffer.format.channelCount)
        for channel in 0..<channels {
            let channelData = buffer.floatChannelData![channel]
            for frame in 0..<Int(buffer.frameLength) {
                // Generate filtered white noise for a 'wind' effect
                let noise = (Float(arc4random_uniform(UINT32_MAX)) / Float(UINT32_MAX)) * 2 - 1
                channelData[frame] = noise * volume * 0.05
            }
        }

        player.scheduleBuffer(buffer, at: nil, options: [.loops], completionHandler: nil)
        if !player.isPlaying { player.play() }
    }

    func stopAllSounds() {
        playerNode?.stop()
    }

    func setVolume(_ newVolume: Float) {
        volume = max(0.0, min(1.0, newVolume))
        audioEngine?.mainMixerNode.outputVolume = volume
        saveAudioSettings()
    }

    func toggleMute() {
        isMuted.toggle()
        audioEngine?.mainMixerNode.outputVolume = isMuted ? 0.0 : volume
        saveAudioSettings()
    }
}
