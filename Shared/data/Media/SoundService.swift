//
//  SoundService.swift
//  GymApp
//
//  Created by Axel Rafael Alcocer Lizardi on 15/08/25.
//

import AVFoundation

final class SoundService {
    static let shared = SoundService()

    private var beepPlayer: AVAudioPlayer?

    // Motor “silencioso” para mantener la sesión en background (opcional)
    private var engine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var silentBuffer: AVAudioPCMBuffer?

    private init() {
        // Configura la sesión una vez
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    // Beep corto (00:03, 00:02, 00:01)
    func playBeep() {
        guard let url = Bundle.main.url(forResource: "beep", withExtension: "mp3") else {
            #if DEBUG
            print("⚠️ Falta beep.mp3 en el bundle")
            #endif
            return
        }
        do {
            beepPlayer = try AVAudioPlayer(contentsOf: url)
            beepPlayer?.prepareToPlay()
            beepPlayer?.play()
        } catch {
            #if DEBUG
            print("⚠️ Error beep: \(error)")
            #endif
        }
    }

    /// Mantiene habilitada la sesión de audio en background
    /// (requiere activar **Background Modes → Audio** en el target)
    func setBackgroundAudioEnabled(_ enabled: Bool) {
        if enabled {
            startSilentEngineIfNeeded()
        } else {
            stopSilentEngine()
        }
    }

    private func startSilentEngineIfNeeded() {
        guard engine == nil else { return }

        let engine = AVAudioEngine()
        let node = AVAudioPlayerNode()
        guard let format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1) else { return }

        let frames = AVAudioFrameCount(0.25 * format.sampleRate)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames) else { return }
        buffer.frameLength = frames // buffer lleno de ceros (silencio)

        engine.attach(node)
        engine.connect(node, to: engine.mainMixerNode, format: format)

        do {
            try engine.start()
            node.play()
            node.scheduleBuffer(buffer, at: nil, options: [.loops], completionHandler: nil)
        } catch {
            #if DEBUG
            print("⚠️ No se pudo iniciar AVAudioEngine: \(error)")
            #endif
            return
        }

        self.engine = engine
        self.playerNode = node
        self.silentBuffer = buffer
    }

    private func stopSilentEngine() {
        playerNode?.stop()
        engine?.stop()
        playerNode = nil
        engine = nil
        silentBuffer = nil
    }
}
