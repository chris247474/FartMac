import AVFoundation

class FartSoundManager {
    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private let lowPassFilter: AVAudioUnitEQ
    private let format: AVAudioFormat

    init() {
        lowPassFilter = AVAudioUnitEQ(numberOfBands: 1)
        lowPassFilter.bands[0].filterType = .lowPass
        lowPassFilter.bands[0].frequency = 380
        lowPassFilter.bands[0].bypass = false

        format = AVAudioFormat(standardFormatWithSampleRate: 44100, channels: 1)!

        engine.attach(playerNode)
        engine.attach(lowPassFilter)
        engine.connect(playerNode, to: lowPassFilter, format: format)
        engine.connect(lowPassFilter, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 1.0

        try? engine.start()
    }

    func playFart() {
        let sampleRate = 44100.0
        let duration = Double.random(in: 0.35...1.4)
        let frameCount = Int(sampleRate * duration)

        guard let buffer = AVAudioPCMBuffer(pcmFormat: format,
                                            frameCapacity: AVAudioFrameCount(frameCount)) else { return }
        buffer.frameLength = AVAudioFrameCount(frameCount)

        let samples = buffer.floatChannelData![0]

        let flutterFreq = Double.random(in: 18...65)
        let rumbleFreq = Double.random(in: 45...120)
        let noiseWeight = Float.random(in: 0.55...0.80)
        let lpfAlpha = Float.random(in: 0.10...0.22)

        var prevLP: Float = 0

        for i in 0..<frameCount {
            let t = Double(i) / sampleRate

            // White noise
            let noise = Float.random(in: -1...1)

            // Low rumble tone
            let rumble = Float(sin(2 * .pi * rumbleFreq * t)) * 0.45

            // Flutter envelope (rectified sine gives a flapping effect)
            let flutter = Float(max(0.0, sin(2 * .pi * flutterFreq * t)))

            // Amplitude envelope: fast attack, flat sustain, gradual tail-off
            let env = Float(fartEnvelope(t: t, duration: duration))

            let raw = (noise * noiseWeight + rumble * (1 - noiseWeight)) * flutter * env * 0.75

            // 1-pole low-pass to shape the noise down into fart territory
            prevLP = prevLP + lpfAlpha * (raw - prevLP)
            samples[i] = prevLP
        }

        playerNode.scheduleBuffer(buffer)
        if !playerNode.isPlaying {
            playerNode.play()
        }
    }

    private func fartEnvelope(t: Double, duration: Double) -> Double {
        let attack = min(0.03, duration * 0.08)
        let release = duration * 0.38
        let releaseStart = duration - release

        if t < attack {
            return t / attack
        } else if t > releaseStart {
            return max(0, 1.0 - (t - releaseStart) / release)
        }
        return 1.0
    }
}
