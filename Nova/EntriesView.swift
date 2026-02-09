//
//  EntriesView.swift
//  Nova
//
//  Alle Einträge im Second Brain – gefiltert nach Kategorie.
//  Jeder Eintrag: Titel (fett), Beschreibung, Datum, Farb-Dot.
//  Tap auf Eintrag → Detailansicht mit Transkript.
//  Erscheint per interaktivem Swipe von der linken Bildschirmkante.
//

import SwiftUI

struct EntriesView: View {
    @State private var entries: [EntryItem] = EntriesView.demoEntries
    @State private var selectedFilter: TaskCategory? = nil
    @State private var showSettings = false
    var onClose: (() -> Void)? = nil

    // MARK: - Gefilterte Einträge

    private var filteredEntries: [EntryItem] {
        guard let filter = selectedFilter else { return entries }
        return entries.filter { $0.category == filter }
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                header
                filterBar
                entryList
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Theme.Colors.background)
            .navigationBarHidden(true)
            .navigationDestination(for: EntryItem.ID.self) { entryID in
                if let entry = entries.first(where: { $0.id == entryID }) {
                    EntryDetailView(entry: entry)
                        .navigationBarHidden(true)
                }
            }
            .navigationDestination(isPresented: $showSettings) {
                SettingsView()
                    .navigationBarHidden(true)
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center) {
            Text("Einträge")
                .font(Theme.Fonts.displayBold(36))
                .foregroundStyle(Theme.Colors.primaryText)

            Spacer()

            // Einstellungen
            Button(action: { showSettings = true }) {
                Image(systemName: "gearshape")
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(Theme.Colors.secondaryText)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 16)
    }

    // MARK: - Filter Pills

    private var filterBar: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Filter-Label mit Icon
            HStack(spacing: 10) {
                Text("Filter")
                    .font(Theme.Fonts.body(14))
                    .foregroundStyle(Theme.Colors.secondaryText)

                Image(systemName: "line.3.horizontal.decrease")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Theme.Colors.secondaryText)
            }
            .padding(.horizontal, 24)

            // Kategorie-Pills (Rand zu Rand scrollbar)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    // "Alle"-Pill
                    filterPill(
                        label: "Alle",
                        count: entries.count,
                        color: Theme.Colors.primaryText,
                        isSelected: selectedFilter == nil
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedFilter = nil
                        }
                    }

                    // Kategorie-Pills
                    ForEach(TaskCategory.allCases) { category in
                        let count = entries.filter { $0.category == category }.count
                        filterPill(
                            label: category.displayName,
                            count: count,
                            color: category.color,
                            isSelected: selectedFilter == category
                        ) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                selectedFilter = (selectedFilter == category) ? nil : category
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
            }
        }
        .padding(.bottom, 12)
    }

    private func filterPill(
        label: String,
        count: Int,
        color: Color,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(label)
                    .font(Theme.Fonts.bodyMedium(13))

                Text("\(count)")
                    .font(Theme.Fonts.body(11))
                    .opacity(0.8)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 7)
            .background(isSelected ? color : color.opacity(0.12))
            .foregroundStyle(isSelected ? .white : color)
            .clipShape(Capsule())
        }
    }

    // MARK: - Einträge-Liste

    private var entryList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(filteredEntries) { entry in
                    NavigationLink(value: entry.id) {
                        entryRow(entry)
                    }
                    .buttonStyle(.plain)

                    // Subtile Trennlinie (aus CLAUDE.md: #E5E5EA)
                    if entry.id != filteredEntries.last?.id {
                        Divider()
                            .background(Theme.Colors.separator)
                            .padding(.horizontal, 24)
                    }
                }
            }
            .padding(.bottom, 40)
        }
    }

    // MARK: - Eintrags-Zeile

    private func entryRow(_ entry: EntryItem) -> some View {
        HStack(alignment: .top, spacing: 12) {
            // Titel + Beschreibung + Datum
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.title)
                    .font(Theme.Fonts.bodyMedium(17))
                    .foregroundStyle(Theme.Colors.primaryText)
                    .lineLimit(2)

                Text(entry.entryDescription)
                    .font(Theme.Fonts.body(14))
                    .foregroundStyle(Theme.Colors.secondaryText)
                    .lineLimit(3)
                    .multilineTextAlignment(.leading)

                Text(entry.formattedDate)
                    .font(Theme.Fonts.body(12))
                    .foregroundStyle(Theme.Colors.subtle)
                    .padding(.top, 2)
            }

            Spacer()

            // Farb-Dot (Kategorie)
            Circle()
                .fill(entry.category.color)
                .frame(width: 10, height: 10)
                .padding(.top, 6)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
    }

    // MARK: - Demo-Daten

    static var demoEntries: [EntryItem] {
        let cal = Calendar.current
        let now = Date()

        return [
            EntryItem(
                title: "Feature-Idee umsetzen",
                description: "Du hast ein Feature erwähnt, das du unbedingt für die Erinnerungs-Einstellung umsetzen willst.",
                transcript: "Ich hatte heute eine richtig gute Idee für die App. Ich will unbedingt eine Erinnerungs-Funktion einbauen, die mich an meine Ziele erinnert. Nicht so nervig wie normale Benachrichtigungen, sondern eher sanft – vielleicht morgens eine kleine Zusammenfassung, was heute ansteht und wie das mit meinen langfristigen Zielen zusammenhängt. So eine Art tägliches Briefing. Das wäre mega.",
                category: .business,
                createdAt: cal.date(byAdding: .day, value: -1, to: now) ?? now
            ),
            EntryItem(
                title: "Nutzer-Research durchführen",
                description: "Erkenntnisse von Nutzern sammeln, um das Feature-Konzept zu verfeinern und den Bedarf zu prüfen.",
                transcript: "Ich muss mal ein paar Leute fragen, wie sie ihre Aufgaben organisieren. Mich interessiert vor allem, ob die auch das Problem haben, dass sie ihre Ziele aus den Augen verlieren. Vielleicht mach ich eine kleine Umfrage oder sprech einfach mal fünf Leute direkt an. Das hilft bestimmt bei der Priorisierung.",
                category: .content,
                createdAt: cal.date(byAdding: .day, value: -2, to: now) ?? now
            ),
            EntryItem(
                title: "Wireframes erstellen",
                description: "Erste Wireframes für die Erinnerungs-Einstellung entwickeln und Layout sowie Funktionalität definieren.",
                transcript: "Okay, heute mal Wireframes skizzieren. Die Erinnerungs-Seite braucht auf jeden Fall einen Toggle für an/aus, eine Uhrzeit-Auswahl und vielleicht so eine Vorschau, wie die Erinnerung aussehen würde. Minimalistisch halten, passt zum Rest der App. Erst mal auf Papier, dann in Figma.",
                category: .business,
                createdAt: cal.date(byAdding: .day, value: -3, to: now) ?? now
            ),
            EntryItem(
                title: "Stakeholder-Review",
                description: "Die Wireframes und Forschungsergebnisse dem Team vorstellen und Feedback einholen.",
                transcript: "Nächste Woche sollte ich die Wireframes und die Research-Ergebnisse mal dem Team zeigen. Am besten kurz und knapp – 15 Minuten reichen. Feedback einsammeln und dann entscheiden, ob wir das Feature in den nächsten Sprint nehmen oder noch iterieren.",
                category: .business,
                createdAt: cal.date(byAdding: .day, value: -4, to: now) ?? now
            ),
            EntryItem(
                title: "Geburtstagsüberraschung planen",
                description: "Geburtstagskarten-Designs und Geschenkideen mit der Familie teilen und abstimmen.",
                transcript: "Mamas Geburtstag ist in drei Wochen! Ich muss mich mit Papa und meiner Schwester abstimmen. Idee: Wir machen eine selbstgestaltete Karte und kochen zusammen ihr Lieblingsgericht. Geschenk könnte ein Wellness-Gutschein sein. Muss ich noch mit den anderen besprechen.",
                category: .life,
                createdAt: cal.date(byAdding: .day, value: -5, to: now) ?? now
            ),
            EntryItem(
                title: "Content-Strategie überarbeiten",
                description: "Die aktuelle Content-Strategie für Social Media analysieren und neue Formate ausprobieren.",
                transcript: "Die Reels laufen gerade besser als die Karussell-Posts. Vielleicht sollte ich den Fokus mehr auf kurze Videos legen. Drei Reels pro Woche statt fünf Posts. Themen: Behind the scenes, Quick Tipps, und ein wöchentliches Update. Mal zwei Wochen testen und die Zahlen vergleichen.",
                category: .content,
                createdAt: cal.date(byAdding: .day, value: -6, to: now) ?? now
            ),
            EntryItem(
                title: "Morgenroutine optimieren",
                description: "Neue Gewohnheiten in die Morgenroutine einbauen – Meditation und Journaling testen.",
                transcript: "Ich will meine Morgenroutine umbauen. Gerade stehe ich auf und geh direkt ans Handy – das ist nicht gut. Plan: Aufstehen, 10 Minuten meditieren, dann kurz journalen was mir durch den Kopf geht, und erst dann Handy checken. Wenn Nova mich morgens erinnern könnte wäre das perfekt.",
                category: .life,
                createdAt: cal.date(byAdding: .day, value: -7, to: now) ?? now
            ),
        ]
    }
}

#Preview {
    EntriesView()
}
