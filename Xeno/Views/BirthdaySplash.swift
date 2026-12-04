import SwiftUI

/// Happy Birthday, Erik! Shown on the first open each December 2nd (Bioluminescent theme;
/// the VFD theme draws its own pixel-matrix version).
struct BirthdaySplash: View {
    @Environment(AppModel.self) private var model
    @State private var pulse = false

    var body: some View {
        ZStack {
            SpaceBackground()
            TimelineView(.animation(minimumInterval: 1 / 30)) { ctx in
                Canvas { g, size in
                    // Drifting bioluminescent confetti.
                    let t = ctx.date.timeIntervalSinceReferenceDate
                    var rng = SeededRandom(seed: 2)
                    let colors = [Theme.alien, Theme.beam, Theme.nebula, Theme.warn]
                    for i in 0..<90 {
                        let x = rng.next() * size.width + CGFloat(sin(t * 0.6 + Double(i))) * 14
                        let speed = 20 + rng.next() * 50
                        let y = (rng.next() * size.height + CGFloat(t) * speed).truncatingRemainder(dividingBy: size.height + 20) - 10
                        let r = 2 + rng.next() * 4
                        g.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r * 1.6)), with: .color(colors[i % colors.count].opacity(0.85)))
                    }
                }
            }
            .ignoresSafeArea()
            .allowsHitTesting(false)

            VStack(spacing: 18) {
                AlienGlyph(color: Theme.alien)
                    .frame(width: 120)
                    .glow(color: Theme.alien, radius: pulse ? 30 : 12)
                    .scaleEffect(pulse ? 1.06 : 0.96)
                Text("🎂").font(.system(size: 64))
                VStack(spacing: 4) {
                    Text("Happy Birthday,").font(.system(size: 30, weight: .semibold, design: .rounded))
                        .foregroundStyle(Theme.text)
                    Text("Erik!").font(.system(size: 64, weight: .heavy, design: .rounded))
                        .foregroundStyle(LinearGradient(colors: [Theme.alien, Theme.beam], startPoint: .leading, endPoint: .trailing))
                        .glow(color: Theme.alien, radius: 14)
                }
                Text("From the Xeno crew 👽").font(.system(.headline, design: .rounded)).foregroundStyle(Theme.textDim)
                Button("Let's go") { model.dismissBirthday() }
                    .buttonStyle(GlowButtonStyle())
                    .frame(maxWidth: 220)
                    .padding(.top, 10)
            }
            .padding(30)
        }
        .onAppear { withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) { pulse = true } }
        .transition(.opacity)
    }
}
