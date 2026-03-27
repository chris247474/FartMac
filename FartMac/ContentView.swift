import SwiftUI

private let fartEmojis = ["💨", "🌬️", "💫", "🌀", "☁️"]
private let fartMessages = [
    "Rip!", "Toot!", "Oops!", "Excuse me!", "Silent but deadly!",
    "Who did that?!", "That was a good one!", "BRAP!", "Pfffft!",
    "The force is strong with this one.", "Nature called.", "Achievement unlocked!"
]

struct ContentView: View {
    @StateObject private var motionManager = MotionManager()
    @State private var fartCount = 0
    @State private var isFarting = false
    @State private var fartEmoji = "🍑"
    @State private var fartMessage = "Slap your Mac to fart!"
    @State private var scale = 1.0
    @State private var rotation = 0.0
    @State private var sensitivity = 2.5
    @State private var particles: [FartParticle] = []

    private let soundManager = FartSoundManager()

    var body: some View {
        ZStack {
            // Particle layer
            ForEach(particles) { particle in
                Text(particle.emoji)
                    .font(.system(size: particle.size))
                    .position(x: particle.x, y: particle.y)
                    .opacity(particle.opacity)
            }

            VStack(spacing: 16) {
                Text("FartMac")
                    .font(.system(size: 28, weight: .black, design: .rounded))

                // Main emoji
                ZStack {
                    if isFarting {
                        Text("💨")
                            .font(.system(size: 40))
                            .offset(x: 60, y: -10)
                            .transition(.asymmetric(
                                insertion: .move(edge: .leading).combined(with: .opacity),
                                removal: .opacity
                            ))
                    }
                    Text(fartEmoji)
                        .font(.system(size: 90))
                        .scaleEffect(scale)
                        .rotationEffect(.degrees(rotation))
                }
                .frame(height: 120)
                .animation(.spring(response: 0.25, dampingFraction: 0.45), value: scale)
                .animation(.spring(response: 0.25, dampingFraction: 0.45), value: rotation)

                // Message
                Text(fartMessage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(height: 36)
                    .animation(.easeInOut, value: fartMessage)

                // Fart counter
                HStack(spacing: 4) {
                    Text("Farts:")
                        .foregroundStyle(.secondary)
                    Text("\(fartCount)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundStyle(.brown)
                        .contentTransition(.numericText())
                }
                .font(.system(size: 16))

                Divider()
                    .padding(.horizontal)

                // Sensitivity slider
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Sensitivity")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(sensitivityLabel)
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: $sensitivity, in: 1.0...5.0, step: 0.5)
                        .tint(.brown)
                        .onChange(of: sensitivity) { _, newValue in
                            motionManager.threshold = 6.0 - newValue // invert: higher slider = more sensitive
                        }
                }
                .padding(.horizontal)

                // Test button & status
                HStack(spacing: 12) {
                    Button("Test Fart") {
                        triggerFart()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.brown)

                    if !motionManager.isAvailable {
                        Label("No motion sensor", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    } else {
                        Label("Sensor active", systemImage: "sensor.tag.radiowaves.forward.fill")
                            .font(.caption)
                            .foregroundStyle(.green)
                    }
                }
            }
            .padding(28)
            .frame(width: 300)
        }
        .frame(width: 300, height: 460)
        .onAppear {
            motionManager.threshold = 6.0 - sensitivity
            motionManager.onSlap = { triggerFart() }
            motionManager.startMonitoring()
        }
        .onDisappear {
            motionManager.stopMonitoring()
        }
    }

    private var sensitivityLabel: String {
        switch sensitivity {
        case ..<2: return "Low"
        case 2..<3.5: return "Medium"
        case 3.5...: return "High"
        default: return "Medium"
        }
    }

    private func triggerFart() {
        soundManager.playFart()
        fartCount += 1
        fartEmoji = Bool.random() ? "🍑" : "💩"
        fartMessage = fartMessages.randomElement()!

        withAnimation {
            isFarting = true
            scale = 1.35
            rotation += Double.random(in: -18...18)
        }
        spawnParticles()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            withAnimation {
                isFarting = false
                scale = 1.0
            }
        }
    }

    private func spawnParticles() {
        let centerX = 150.0
        let centerY = 200.0
        let newParticles = (0..<6).map { _ in
            FartParticle(
                emoji: fartEmojis.randomElement()!,
                x: centerX + Double.random(in: -30...30),
                y: centerY + Double.random(in: -30...30),
                size: CGFloat.random(in: 14...28),
                opacity: 1.0
            )
        }
        particles.append(contentsOf: newParticles)

        // Animate them flying out and fading
        withAnimation(.easeOut(duration: 0.9)) {
            for i in (particles.count - newParticles.count)..<particles.count {
                particles[i].x += Double.random(in: -80...80)
                particles[i].y += Double.random(in: -100...20)
                particles[i].opacity = 0
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            particles.removeFirst(min(newParticles.count, particles.count))
        }
    }
}

struct FartParticle: Identifiable {
    let id = UUID()
    var emoji: String
    var x: Double
    var y: Double
    var size: CGFloat
    var opacity: Double
}
