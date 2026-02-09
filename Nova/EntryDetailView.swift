//
//  EntryDetailView.swift
//  Nova
//
//  Detailansicht eines Eintrags – zeigt Titel, Kategorie-Dot,
//  Datum und das vollständige Transkript.
//

import SwiftUI

struct EntryDetailView: View {
    let entry: EntryItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header
            ScrollView {
                content
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.background)
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Theme.Colors.primaryText)
            }

            Spacer()

            // Kategorie-Dot
            Circle()
                .fill(entry.category.color)
                .frame(width: 10, height: 10)
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    // MARK: - Inhalt

    private var content: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Titel
            Text(entry.title)
                .font(Theme.Fonts.displayBold(28))
                .foregroundStyle(Theme.Colors.primaryText)

            // Datum + Kategorie
            HStack(spacing: 8) {
                Text(entry.formattedDateLong)
                    .font(Theme.Fonts.body(13))
                    .foregroundStyle(Theme.Colors.subtle)

                Text("·")
                    .foregroundStyle(Theme.Colors.subtle)

                Text(entry.category.displayName)
                    .font(Theme.Fonts.bodyMedium(13))
                    .foregroundStyle(entry.category.color)
            }

            // Trennlinie
            Divider()
                .background(Theme.Colors.separator)
                .padding(.vertical, 4)

            // Beschreibung
            Text(entry.entryDescription)
                .font(Theme.Fonts.body(15))
                .foregroundStyle(Theme.Colors.secondaryText)
                .lineSpacing(4)

            // Transkript-Sektion
            if !entry.transcript.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Transkript")
                        .font(Theme.Fonts.displayBold(20))
                        .foregroundStyle(Theme.Colors.primaryText)
                        .padding(.top, 8)

                    Text(entry.transcript)
                        .font(Theme.Fonts.body(15))
                        .foregroundStyle(Theme.Colors.primaryText)
                        .lineSpacing(6)
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 40)
    }
}

#Preview {
    EntryDetailView(
        entry: EntryItem(
            title: "Feature-Idee umsetzen",
            description: "Du hast ein Feature erwähnt, das du unbedingt umsetzen willst.",
            transcript: "Ich hatte heute eine Idee für die App. Ich will unbedingt eine Erinnerungs-Funktion einbauen, die mich an meine Ziele erinnert. Nicht so nervig wie normale Benachrichtigungen, sondern eher sanft – vielleicht morgens eine kleine Zusammenfassung, was heute ansteht und wie das mit meinen Zielen zusammenhängt.",
            category: .business
        )
    )
}
