//
//  SettingsView.swift
//  Nova
//
//  Einstellungen: Darstellung, Name, API Keys, Kategorien,
//  Benachrichtigungen, Sprache.
//  Ultra-minimalistisch – nur Text, Trennlinien, kein Farbüberschuss.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss

    // MARK: - State

    // Darstellung
    @AppStorage("darkMode") private var darkMode = false

    // Profil
    @AppStorage("userName") private var userName = "Jim"

    // API Keys
    @AppStorage("anthropicKey") private var anthropicKey = ""
    @AppStorage("whisperKey") private var whisperKey = ""

    // Benachrichtigungen
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    @AppStorage("dailyBriefingHour") private var dailyBriefingHour = 8
    @AppStorage("dailyBriefingMinute") private var dailyBriefingMinute = 0

    // Sprache
    @AppStorage("appLanguage") private var appLanguage = "de"

    // Kategorien (Demo – in Produktion aus Store)
    @State private var categories: [EditableCategory] = [
        EditableCategory(name: "Leben", color: Theme.Colors.life),
        EditableCategory(name: "Business", color: Theme.Colors.business),
        EditableCategory(name: "Content", color: Theme.Colors.content),
    ]

    @State private var showAPIKeys = false
    @State private var briefingDate = Date()

    var body: some View {
        VStack(spacing: 0) {
            header
            settingsList
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.background)
        .onAppear {
            var components = DateComponents()
            components.hour = dailyBriefingHour
            components.minute = dailyBriefingMinute
            briefingDate = Calendar.current.date(from: components) ?? Date()
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center) {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Theme.Colors.primaryText)
            }

            Spacer()

            Text("Einstellungen")
                .font(Theme.Fonts.displayBold(22))
                .foregroundStyle(Theme.Colors.primaryText)

            Spacer()

            // Platzhalter für Symmetrie
            Color.clear
                .frame(width: 18, height: 18)
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 16)
    }

    // MARK: - Einstellungs-Liste

    private var settingsList: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                appearanceSection
                profileSection
                apiKeysSection
                categoriesSection
                notificationsSection
                languageSection
                aboutSection
            }
            .padding(.bottom, 40)
        }
    }

    // MARK: - Darstellung

    private var appearanceSection: some View {
        settingsSection("Darstellung") {
            settingsRow("Dark Mode") {
                Toggle("", isOn: $darkMode)
                    .labelsHidden()
                    .tint(Theme.Colors.primaryText)
            }
        }
    }

    // MARK: - Profil

    private var profileSection: some View {
        settingsSection("Profil") {
            settingsRow("Name") {
                TextField("Dein Name", text: $userName)
                    .font(Theme.Fonts.body(16))
                    .foregroundStyle(Theme.Colors.secondaryText)
                    .multilineTextAlignment(.trailing)
            }
        }
    }

    // MARK: - API Keys

    private var apiKeysSection: some View {
        settingsSection("API Keys") {
            VStack(spacing: 14) {
                Button(action: { withAnimation(.easeInOut(duration: 0.25)) { showAPIKeys.toggle() } }) {
                    HStack {
                        Text("API Keys verwalten")
                            .font(Theme.Fonts.body(16))
                            .foregroundStyle(Theme.Colors.primaryText)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Theme.Colors.subtle)
                            .rotationEffect(.degrees(showAPIKeys ? 90 : 0))
                    }
                }

                if showAPIKeys {
                    VStack(spacing: 12) {
                        apiKeyField(
                            label: "Anthropic Claude",
                            placeholder: "sk-ant-...",
                            text: $anthropicKey
                        )
                        apiKeyField(
                            label: "OpenAI Whisper",
                            placeholder: "sk-...",
                            text: $whisperKey
                        )
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
    }

    private func apiKeyField(label: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(Theme.Fonts.body(12))
                .foregroundStyle(Theme.Colors.subtle)
            SecureField(placeholder, text: text)
                .font(Theme.Fonts.body(14))
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Theme.Colors.separator, lineWidth: 1)
                )
        }
    }

    // MARK: - Kategorien

    private var categoriesSection: some View {
        settingsSection("Kategorien") {
            VStack(spacing: 12) {
                ForEach($categories) { $category in
                    HStack(spacing: 12) {
                        // Farb-Dot – einziger Farbakzent
                        Circle()
                            .fill(category.color)
                            .frame(width: 10, height: 10)

                        TextField("Kategorie", text: $category.name)
                            .font(Theme.Fonts.body(16))
                            .foregroundStyle(Theme.Colors.primaryText)

                        Spacer()

                        // Dezente Farbauswahl
                        HStack(spacing: 5) {
                            colorDot(Theme.Colors.life, isSelected: category.color == Theme.Colors.life) {
                                category.color = Theme.Colors.life
                            }
                            colorDot(Theme.Colors.business, isSelected: category.color == Theme.Colors.business) {
                                category.color = Theme.Colors.business
                            }
                            colorDot(Theme.Colors.content, isSelected: category.color == Theme.Colors.content) {
                                category.color = Theme.Colors.content
                            }
                        }
                    }
                }

                // Kategorie hinzufügen
                Button {
                    withAnimation {
                        categories.append(EditableCategory(name: "", color: Theme.Colors.subtle))
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "plus")
                            .font(.system(size: 13, weight: .medium))
                        Text("Hinzufügen")
                            .font(Theme.Fonts.body(14))
                    }
                    .foregroundStyle(Theme.Colors.secondaryText)
                    .padding(.top, 4)
                }
            }
        }
    }

    private func colorDot(_ color: Color, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Circle()
                .fill(color)
                .frame(width: 14, height: 14)
                .opacity(isSelected ? 1.0 : 0.3)
        }
    }

    // MARK: - Benachrichtigungen

    private var notificationsSection: some View {
        settingsSection("Benachrichtigungen") {
            VStack(spacing: 14) {
                settingsRow("Erinnerungen") {
                    Toggle("", isOn: $notificationsEnabled)
                        .labelsHidden()
                        .tint(Theme.Colors.primaryText)
                }

                if notificationsEnabled {
                    settingsRow("Tägliches Briefing") {
                        DatePicker("", selection: $briefingDate, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                            .onChange(of: briefingDate) { _, newValue in
                                let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
                                dailyBriefingHour = components.hour ?? 8
                                dailyBriefingMinute = components.minute ?? 0
                            }
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
        }
    }

    // MARK: - Sprache

    private var languageSection: some View {
        settingsSection("Sprache") {
            settingsRow("App-Sprache") {
                Picker("", selection: $appLanguage) {
                    Text("Deutsch").tag("de")
                    Text("English").tag("en")
                }
                .pickerStyle(.menu)
                .tint(Theme.Colors.secondaryText)
            }
        }
    }

    // MARK: - Über Nova

    private var aboutSection: some View {
        settingsSection("Über Nova") {
            VStack(spacing: 8) {
                settingsRow("Version") {
                    Text("1.0.0")
                        .font(Theme.Fonts.body(16))
                        .foregroundStyle(Theme.Colors.subtle)
                }
                settingsRow("Entwickelt von") {
                    Text("Jim")
                        .font(Theme.Fonts.body(16))
                        .foregroundStyle(Theme.Colors.subtle)
                }
            }
        }
    }

    // MARK: - Hilfsfunktionen

    /// Einstellungs-Zeile: Label links, Control rechts
    private func settingsRow<Content: View>(
        _ label: String,
        @ViewBuilder trailing: () -> Content
    ) -> some View {
        HStack {
            Text(label)
                .font(Theme.Fonts.body(16))
                .foregroundStyle(Theme.Colors.primaryText)
            Spacer()
            trailing()
        }
    }

    /// Sektion mit Titel + Trennlinie
    private func settingsSection<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(Theme.Fonts.bodyMedium(11))
                .foregroundStyle(Theme.Colors.subtle)
                .tracking(1)
                .padding(.horizontal, 24)
                .padding(.top, 24)

            VStack(alignment: .leading, spacing: 0) {
                content()
            }
            .padding(.horizontal, 24)
            .padding(.top, 4)

            Divider()
                .background(Theme.Colors.separator)
                .padding(.horizontal, 24)
                .padding(.top, 8)
        }
    }
}

// MARK: - Editierbare Kategorie

struct EditableCategory: Identifiable, Equatable {
    let id = UUID()
    var name: String
    var color: Color

    static func == (lhs: EditableCategory, rhs: EditableCategory) -> Bool {
        lhs.id == rhs.id && lhs.name == rhs.name
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
