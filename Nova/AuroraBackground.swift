//
//  AuroraBackground.swift
//  Nova
//
//  Zeigt den Gradient-Hintergrund aus dem Figma-Design
//  als vollflächiges Bild an.
//

import SwiftUI

struct AuroraBackground: View {
    var body: some View {
        Image("GradientBackground")
            .resizable()
            .aspectRatio(contentMode: .fill)
            .ignoresSafeArea()
    }
}

#Preview {
    AuroraBackground()
}
