import AVFoundation
import Foundation
import WatchKit

/// Original synthesized retro beeps. No audio files are bundled or played;
/// every tone below is generated in code as a short square-wave-ish blip
/// reminiscent of a handheld device.
final class SoundManager: @unchecked Sendable {
    static let shared = SoundManager()

    enum Event {
        case select
        case confirm
        case back
        case wattEarned
        case encounter
        case throwBall
        case catchSuccess
        case fail
        case dowsingFound
        case evolution

        var notes: [(Double, Double)] {
            switch self {
            case .select: return [(880, 0.05)]
            case .confirm: return [(880, 0.06), (1320, 0.09)]
            case .back: return [(880, 0.06), (587, 0.09)]
            case .wattEarned: return [(1319, 0.06), (1760, 0.10)]
            case .encounter: return [(659, 0.07), (880, 0.07), (1109, 0.07), (1319, 0.12)]
            case .throwBall: return [(523, 0.05), (784, 0.05), (1047, 0.08)]
            case .catchSuccess: return [(784, 0.09), (988, 0.09), (1175, 0.09), (1568, 0.18)]
            case .fail: return [(392, 0.12), (330, 0.12), (262, 0.20)]
            case .dowsingFound: return [(988, 0.07), (1319, 0.07), (1760, 0.14)]
            case .evolution: return [(523, 0.10), (659, 0.10), (784, 0.10), (1047, 0.10), (1319, 0.22)]
            }
        }

        var haptic: WKHapticType? {
            switch self {
            case .confirm, .select, .back, .throwBall: return nil
            case .wattEarned, .dowsingFound: return .click
            case .encounter: return .notification
            case .catchSuccess, .evolution: return .success
            case .fail: return .failure
            }
        }
    }

    private static let enabledKey = "soundEffectsEnabled"
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var isConfigured = false
    private let lock = NSLock()

    private init() {}

    var isEnabled: Bool {
        get {
            if UserDefaults.standard.object(forKey: Self.enabledKey) == nil { return true }
            return UserDefaults.standard.bool(forKey: Self.enabledKey)
        }
        set { UserDefaults.standard.set(newValue, forKey: Self.enabledKey) }
    }

    func toggleEnabled() {
        isEnabled.toggle()
        if isEnabled { play(.confirm) }
    }

    func play(_ event: Event) {
        guard isEnabled else { return }
        if let haptic = event.haptic {
            DispatchQueue.main.async { WKInterfaceDevice.current().play(haptic) }
        }
        guard let buffer = Self.makeBuffer(notes: event.notes) else { return }
        lock.lock()
        defer { lock.unlock() }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            if !isConfigured {
                engine.attach(player)
                engine.connect(player, to: engine.mainMixerNode, format: buffer.format)
                engine.mainMixerNode.outputVolume = 0.6
                isConfigured = true
            }
            if !engine.isRunning { try engine.start() }
            player.stop()
            player.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
            player.play()
        } catch {
            // Sound is decorative: never let audio failures affect gameplay.
        }
    }

    private static func makeBuffer(notes: [(Double, Double)]) -> AVAudioPCMBuffer? {
        let sampleRate = 44_100.0
        let gap = 0.02
        let totalDuration = notes.reduce(0) { $0 + $1.1 } + gap * Double(max(notes.count - 1, 0))
        let frameCount = AVAudioFrameCount(totalDuration * sampleRate)
        guard frameCount > 0,
              let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let channel = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = frameCount
        var frame = 0
        for (index, note) in notes.enumerated() {
            let noteFrames = Int(note.1 * sampleRate)
            for i in 0..<noteFrames {
                guard frame < Int(frameCount) else { break }
                let t = Double(i) / sampleRate
                let phase = sin(2 * Double.pi * note.0 * t)
                let square = phase >= 0 ? 1.0 : -1.0
                let progress = Double(i) / Double(max(noteFrames, 1))
                let envelope = min(progress / 0.08, 1.0) * min((1.0 - progress) / 0.15, 1.0)
                channel[frame] = Float((0.75 * square + 0.25 * phase) * 0.18 * envelope)
                frame += 1
            }
            if index < notes.count - 1 { frame += Int(gap * sampleRate) }
        }
        return buffer
    }
}
extension BattleOutcome {
    var soundEvent: SoundManager.Event {
        switch self {
        case .caught: return .catchSuccess
        case .fled, .playerFled,.failed: return .fail
        }
    }
}
