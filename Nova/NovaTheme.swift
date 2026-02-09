//
//  NovaTheme.swift
//  Nova
//
//  Design-System: Farben, Schriften, Abstände.
//  Fonts: EB Garamond (Headlines/Antworten) + Inter (UI)
//  Dark Mode: Adaptive Farben via plattform-spezifische APIs.
//

import SwiftUI

// MARK: - Adaptive Color Helper

#if canImport(UIKit)
import UIKit

extension Color {
    /// Erstellt eine adaptive Farbe, die auf Light/Dark Mode reagiert.
    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor { traitCollection in
            traitCollection.userInterfaceStyle == .dark
                ? UIColor(dark)
                : UIColor(light)
        })
    }
}
#elseif canImport(AppKit)
import AppKit

extension Color {
    /// Erstellt eine adaptive Farbe, die auf Light/Dark Mode reagiert.
    init(light: Color, dark: Color) {
        self.init(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
                ? NSColor(dark)
                : NSColor(light)
        })
    }
}
#endif

enum Theme {

    // MARK: - Farben

    enum Colors {
        // Hintergründe
        static let background = Color(
            light: .white,
            dark: Color(red: 0.11, green: 0.11, blue: 0.12) // #1C1C1E
        )

        static let secondaryBackground = Color(
            light: Color(red: 242/255, green: 242/255, blue: 247/255), // #F2F2F7
            dark: Color(red: 0.17, green: 0.17, blue: 0.18) // #2C2C2E
        )

        // Text
        static let primaryText = Color(light: .black, dark: .white)
        static let secondaryText = Color(
            light: .black.opacity(0.5),
            dark: .white.opacity(0.6)
        )
        static let subtle = Color(
            light: .gray,
            dark: Color(red: 0.56, green: 0.56, blue: 0.58) // #8E8E93
        )

        // Eingabefeld
        static let inputBackground = Color(
            light: .white.opacity(0.65),
            dark: .white.opacity(0.08)
        )
        static let inputBorder = Color(
            light: .white.opacity(0.8),
            dark: .white.opacity(0.15)
        )

        // Trennlinien
        static let separator = Color(
            light: Color(red: 229/255, green: 229/255, blue: 234/255), // #E5E5EA
            dark: Color(red: 0.22, green: 0.22, blue: 0.23) // #38383A
        )

        // Chat-Bubbles
        static let novaBubble = Color(
            light: Color(red: 242/255, green: 242/255, blue: 247/255), // #F2F2F7
            dark: Color(red: 0.17, green: 0.17, blue: 0.18) // #2C2C2E
        )

        // Blur-Oval im Chat (Kontrast-Hintergrund für Text)
        static let blurOval = Color(
            light: .white.opacity(0.8),
            dark: .black.opacity(0.5)
        )

        // Kategorien (aus CLAUDE.md) – bleiben in beiden Modi gleich
        static let life = Color(red: 1, green: 107/255, blue: 107/255)
        static let business = Color(red: 52/255, green: 199/255, blue: 89/255)
        static let content = Color(red: 0, green: 122/255, blue: 1)

        // Waveform / Aufnahme
        static let waveRed = Color(red: 1.0, green: 0.32, blue: 0.32)

        // Aurora-Gradient Farben
        static let auroraGreen = Color(red: 0.25, green: 0.82, blue: 0.68)
        static let auroraPurple = Color(red: 0.58, green: 0.42, blue: 0.92)
    }

    // MARK: - Schriften
    //
    // EB Garamond = Elegante Serifenschrift (Headlines, Nova-Antworten)
    // EB Garamond Italic = Für Schlagwörter/Keywords
    // Inter = Moderne Sans-Serif (UI-Elemente, Eingabefelder)

    enum Fonts {
        // Headlines & Display (EB Garamond)
        static func display(_ size: CGFloat) -> Font {
            .custom("EB Garamond", size: size)
        }

        static func displayBold(_ size: CGFloat) -> Font {
            .custom("EB Garamond", size: size).weight(.bold)
        }

        static func displayItalic(_ size: CGFloat) -> Font {
            .custom("EB Garamond", size: size).italic()
        }

        // Body / UI (Inter)
        static func body(_ size: CGFloat) -> Font {
            .custom("Inter", size: size)
        }

        static func bodyMedium(_ size: CGFloat) -> Font {
            .custom("Inter", size: size).weight(.medium)
        }

        static func bodyLight(_ size: CGFloat) -> Font {
            .custom("Inter", size: size).weight(.light)
        }

        static func bodyItalic(_ size: CGFloat) -> Font {
            .custom("Inter", size: size).italic()
        }

        // Alias
        static func headline(_ size: CGFloat) -> Font {
            display(size)
        }
    }
}
