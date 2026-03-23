@preconcurrency import AVFoundation
import UIKit

/// Manages ambient sound and sound effects using AVAudioEngine.
/// All sounds are generated procedurally — no audio files needed.
///
/// Features:
/// - Ambient wind loop (white noise filtered to sound like gentle breeze)
/// - Whoosh sound effect on reset
@MainActor
final class AmbientSoundManager {
    private var audioEngine: AVAudioEngine?
    private var ambientNode: AVAudioPlayerNode?
    private var whooshNode: AVAudioPlayerNode?
    private var isPlaying = false

    // Audio format: 44.1 kHz mono float32
    private let sampleRate: Double = 44100
    private let format: AVAudioFormat

    init() {
        self.format = AVAudioFormat(
            standardFormatWithSampleRate: sampleRate,
            channels: 1
        )!
    }

    /// Start the ambient wind sound. Very low volume, almost subconscious.
    func startAmbient() {
        guard !isPlaying else { return }

        do {
            // Configure audio session for ambient playback
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: .mixWithOthers)
            try session.setActive(true)
        } catch {
            print("AmbientSoundManager: Audio session error: \(error)")
            return
        }

        let engine = AVAudioEngine()
        let playerNode = AVAudioPlayerNode()

        engine.attach(playerNode)

        // Low-pass EQ to make white noise sound like wind
        let eq = AVAudioUnitEQ(numberOfBands: 1)
        eq.bands[0].filterType = .lowPass
        eq.bands[0].frequency = 800
        eq.bands[0].bandwidth = 1.0
        eq.bands[0].bypass = false
        engine.attach(eq)

        // Chain: playerNode -> EQ -> mainMixer
        engine.connect(playerNode, to: eq, format: format)
        engine.connect(eq, to: engine.mainMixerNode, format: format)

        // Very low volume — almost subconscious
        engine.mainMixerNode.outputVolume = 0.06

        do {
            try engine.start()
        } catch {
            print("AmbientSoundManager: Engine start error: \(error)")
            return
        }

        // Generate and schedule a looping wind buffer
        if let windBuffer = generateWindBuffer(duration: 4.0) {
            playerNode.scheduleBuffer(windBuffer, at: nil, options: .loops)
            playerNode.play()
        }

        self.audioEngine = engine
        self.ambientNode = playerNode
        self.isPlaying = true
    }

    /// Play a short whoosh sound effect (for reset/wind sweep).
    func playWhoosh() {
        guard let engine = audioEngine, engine.isRunning else { return }

        let whooshPlayer = AVAudioPlayerNode()
        engine.attach(whooshPlayer)

        // Higher cutoff for whoosh — more presence than ambient
        let eq = AVAudioUnitEQ(numberOfBands: 1)
        eq.bands[0].filterType = .bandPass
        eq.bands[0].frequency = 1200
        eq.bands[0].bandwidth = 2.0
        eq.bands[0].bypass = false
        engine.attach(eq)

        engine.connect(whooshPlayer, to: eq, format: format)
        engine.connect(eq, to: engine.mainMixerNode, format: format)

        if let whooshBuffer = generateWhooshBuffer(duration: 0.6) {
            whooshPlayer.scheduleBuffer(whooshBuffer) {
                DispatchQueue.main.async { [weak engine] in
                    engine?.detach(whooshPlayer)
                    engine?.detach(eq)
                }
            }
            whooshPlayer.volume = 0.15
            whooshPlayer.play()
        }
    }

    /// Stop all sound.
    func stop() {
        ambientNode?.stop()
        audioEngine?.stop()
        isPlaying = false
        audioEngine = nil
        ambientNode = nil
    }

    // MARK: - Buffer Generation

    /// Generates a buffer of filtered noise that sounds like gentle wind.
    private nonisolated func generateWindBuffer(duration: Double) -> AVAudioPCMBuffer? {
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount

        guard let channelData = buffer.floatChannelData?[0] else { return nil }

        // Generate brown noise (smoother than white noise — more wind-like)
        // Brown noise = integrated white noise
        var lastValue: Float = 0
        for i in 0..<Int(frameCount) {
            let white = Float.random(in: -1...1)
            lastValue = (lastValue + (0.02 * white)) / 1.02
            // Gentle amplitude envelope for seamless looping
            let position = Float(i) / Float(frameCount)
            let envelope = smoothEnvelope(position: position, fadeLength: 0.05)
            channelData[i] = lastValue * 15.0 * envelope
        }

        return buffer
    }

    /// Generates a short whoosh — noise with a fast attack and decay envelope.
    private nonisolated func generateWhooshBuffer(duration: Double) -> AVAudioPCMBuffer? {
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount

        guard let channelData = buffer.floatChannelData?[0] else { return nil }

        var lastValue: Float = 0
        for i in 0..<Int(frameCount) {
            let white = Float.random(in: -1...1)
            lastValue = (lastValue + (0.04 * white)) / 1.02
            // Fast attack, slow decay envelope
            let position = Float(i) / Float(frameCount)
            let envelope: Float
            if position < 0.15 {
                envelope = position / 0.15 // Fast ramp up
            } else {
                envelope = (1.0 - position) / 0.85 // Slow fade out
            }
            channelData[i] = lastValue * 20.0 * envelope * envelope
        }

        return buffer
    }

    /// Smooth fade in/out for seamless looping.
    private nonisolated func smoothEnvelope(position: Float, fadeLength: Float) -> Float {
        if position < fadeLength {
            return position / fadeLength
        } else if position > (1.0 - fadeLength) {
            return (1.0 - position) / fadeLength
        }
        return 1.0
    }

    deinit {
        audioEngine?.stop()
    }
}
