//
//  VoiceWaveform.swift
//  Nova
//
//  Animierte Waveform-Balken für die Spracheingabe.
//  Rote Balken mit unterschiedlichen Höhen, pulsierend im Glass-Eingabefeld.
//  Nutzt TimelineView für flüssige 60fps-Animation.
//  Füllt die gesamte verfügbare Breite dynamisch aus.
//

import SwiftUI

/// Animierte Waveform mit überlagerten Sinuswellen.
/// Passt sich per GeometryReader an die verfügbare Breite an.
struct AnimatedVoiceWaveform: View {
    private let barWidth: CGFloat = 2.5
    private let barSpacing: CGFloat = 2
    private let maxHeight: CGFloat = 26
    private let minHeight: CGFloat = 3

    /// Nova Waveform-Rot – aus Theme (abgeleitet von Kategorie "Leben")
    private let waveColor = Theme.Colors.waveRed

    var body: some View {
        GeometryReader { geo in
            let totalBarSlot = barWidth + barSpacing
            let barCount = max(1, Int(geo.size.width / totalBarSlot))

            TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate

                HStack(alignment: .center, spacing: barSpacing) {
                    ForEach(0..<barCount, id: \.self) { index in
                        RoundedRectangle(cornerRadius: barWidth / 2)
                            .fill(waveColor.opacity(opacity(for: index, count: barCount)))
                            .frame(width: barWidth, height: barHeight(for: index, count: barCount, at: time))
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .frame(height: maxHeight)
    }

    /// Berechnet die Höhe pro Balken.
    /// Drei überlagerte Sinuswellen mit Gauss-Hüllkurve (Mitte laut, Ränder leise).
    private func barHeight(for index: Int, count: Int, at time: Double) -> CGFloat {
        guard count > 1 else { return minHeight }

        let normalizedPos = Double(index) / Double(count - 1)
        let distFromCenter = abs(normalizedPos - 0.5) * 2.0

        // Gauss-Hüllkurve: sanfter Abfall zu den Rändern
        let envelope = exp(-2.0 * distFromCenter * distFromCenter)

        // Drei Wellen mit unterschiedlichen Geschwindigkeiten und Phasen
        let wave1 = sin(time * 3.8 + Double(index) * 0.4)  * 0.35
        let wave2 = sin(time * 5.5 + Double(index) * 0.65) * 0.25
        let wave3 = sin(time * 2.2 + Double(index) * 0.25) * 0.40

        let combined = (wave1 + wave2 + wave3) * envelope
        let normalized = (combined + 1.0) / 2.0  // 0…1

        return minHeight + (maxHeight - minHeight) * normalized
    }

    /// Leichte Transparenz an den Rändern für weicheren Auslauf
    private func opacity(for index: Int, count: Int) -> Double {
        guard count > 1 else { return 1.0 }
        let normalizedPos = Double(index) / Double(count - 1)
        let distFromCenter = abs(normalizedPos - 0.5) * 2.0
        return 1.0 - (distFromCenter * 0.35)
    }
}

#Preview {
    ZStack {
        Color(white: 0.95)
        GlassEffectContainer(spacing: 12) {
            AnimatedVoiceWaveform()
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .glassEffect(
                    .regular.tint(Theme.Colors.waveRed.opacity(0.1)).interactive(),
                    in: .rect(cornerRadius: 28)
                )
        }
        .padding(.horizontal, 20)
    }
}
