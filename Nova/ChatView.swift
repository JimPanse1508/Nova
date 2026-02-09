//
//  ChatView.swift
//  Nova
//
//  Home-Screen nach Figma-Design:
//  Aurora-Gradient, zentrierter Typewriter-Text, Eingabefeld mit Mikrofon.
//  Format: iPhone 17 (402×874)
//
//  Navigation:
//  - Icon oben rechts → TaskListView (fullScreenCover)
//  - Swipe von links → EntriesView (interaktives Slide-In)
//

import SwiftUI

struct ChatView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var responseText = ""
    @State private var visibleCharCount = 0
    @State private var inputText = ""
    @State private var isThinking = false
    @State private var contentVisible = false
    @State private var currentTask: Task<Void, Never>?
    @State private var isRecording = false
    @State private var showTaskList = false

    // Entries Slide-In State
    @State private var entriesDragOffset: CGFloat = 0
    @State private var entriesVisible = false

    @Namespace private var inputNamespace
    @FocusState private var isInputFocused: Bool

    /// Baut einen AttributedString aus `responseText` auf,
    /// wobei Wörter zwischen *Sternchen* kursiv gesetzt werden.
    /// Nur die ersten `visibleCharCount` Zeichen (ohne *) werden angezeigt.
    private var displayedAttributedText: AttributedString {
        var result = AttributedString()
        var remaining = visibleCharCount
        let parts = responseText.components(separatedBy: "*")

        for (index, part) in parts.enumerated() {
            if part.isEmpty { continue }
            guard remaining > 0 else { break }

            let visible = String(part.prefix(remaining))
            var attr = AttributedString(visible)
            if index % 2 == 1 {
                // Keyword → EB Garamond Italic
                attr.font = .custom("EB Garamond", size: 25).italic()
            } else {
                attr.font = .custom("EB Garamond", size: 25)
            }
            result.append(attr)
            remaining -= visible.count
        }
        return result
    }

    var body: some View {
        GeometryReader { geo in
            let screenWidth = geo.size.width

            ZStack {
                // MARK: - Hauptinhalt (Chat)
                VStack(spacing: 0) {
                    header
                    Spacer()
                    centerContent
                    Spacer()
                    inputBar
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(
                    ZStack {
                        // Dark Mode: dunkler Hintergrund unter dem Gradient
                        if colorScheme == .dark {
                            Theme.Colors.background
                                .ignoresSafeArea()
                        }

                        Image("GradientBackground")
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .ignoresSafeArea()
                            .opacity(colorScheme == .dark ? 0.3 : 1.0)
                    }
                )

                // MARK: - Entries Overlay (Slide-In von links)

                // Dunkler Hintergrund-Dimmer
                if entriesVisible || entriesDragOffset > 0 {
                    Color.black
                        .opacity(entriesProgress(screenWidth: screenWidth) * 0.4)
                        .ignoresSafeArea()
                        .onTapGesture { closeEntries() }
                        .allowsHitTesting(entriesVisible)
                }

                // EntriesView – von links eingeschoben
                EntriesView(onClose: { closeEntries() })
                    .frame(width: screenWidth)
                    .offset(x: entriesXOffset(screenWidth: screenWidth))
                    .gesture(
                        DragGesture(minimumDistance: 20)
                            .onChanged { value in
                                // Nur nach links ziehen zum Schließen
                                if entriesVisible && value.translation.width < 0 {
                                    entriesDragOffset = value.translation.width
                                }
                            }
                            .onEnded { value in
                                if entriesVisible {
                                    if value.translation.width < -80 || value.predictedEndTranslation.width < -150 {
                                        closeEntries()
                                    } else {
                                        withAnimation(.spring(duration: 0.35, bounce: 0.0)) {
                                            entriesDragOffset = 0
                                        }
                                    }
                                }
                            }
                    )
            }
            .gesture(
                DragGesture(minimumDistance: 20, coordinateSpace: .global)
                    .onChanged { value in
                        // Nur von der linken Kante starten (< 30px)
                        guard !entriesVisible else { return }
                        let startX = value.startLocation.x
                        guard startX < 30 else { return }

                        let drag = max(0, value.translation.width)
                        entriesDragOffset = drag
                    }
                    .onEnded { value in
                        guard !entriesVisible else { return }
                        let startX = value.startLocation.x
                        guard startX < 30 else {
                            entriesDragOffset = 0
                            return
                        }

                        // Schwelle: >35% gezogen oder schneller Swipe
                        if value.translation.width > screenWidth * 0.35
                            || value.predictedEndTranslation.width > screenWidth * 0.5 {
                            openEntries()
                        } else {
                            withAnimation(.spring(duration: 0.3, bounce: 0.0)) {
                                entriesDragOffset = 0
                            }
                        }
                    }
            )
        }
        .onAppear { showWelcome() }
        .onDisappear { currentTask?.cancel() }
        .fullScreenCover(isPresented: $showTaskList) {
            TaskListView()
        }
    }

    // MARK: - Entries Slide-In Berechnungen

    /// Fortschritt 0…1 (0 = geschlossen, 1 = offen)
    private func entriesProgress(screenWidth: CGFloat) -> CGFloat {
        guard screenWidth > 0 else { return 0 }
        if entriesVisible {
            // Offen, Drag zieht nach links (negativ)
            return max(0, min(1, 1 + entriesDragOffset / screenWidth))
        } else {
            // Geschlossen, Drag zieht nach rechts (positiv)
            return max(0, min(1, entriesDragOffset / screenWidth))
        }
    }

    /// X-Offset der EntriesView
    private func entriesXOffset(screenWidth: CGFloat) -> CGFloat {
        if entriesVisible {
            // Offen → Offset 0, Drag zieht nach links
            return min(0, entriesDragOffset)
        } else {
            // Geschlossen → komplett links ausgeblendet, Drag schiebt rein
            return -screenWidth + entriesDragOffset
        }
    }

    private func openEntries() {
        withAnimation(.spring(duration: 0.35, bounce: 0.0)) {
            entriesVisible = true
            entriesDragOffset = 0
        }
    }

    private func closeEntries() {
        withAnimation(.spring(duration: 0.35, bounce: 0.0)) {
            entriesVisible = false
            entriesDragOffset = 0
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center) {
            // Links: Nova + Untertitel
            VStack(alignment: .leading, spacing: -2) {
                Text("Nova")
                    .font(Theme.Fonts.displayBold(36))
                    .foregroundStyle(Theme.Colors.primaryText)

                Text("Jim's Second Brain")
                    .font(Theme.Fonts.body(15))
                    .foregroundStyle(Theme.Colors.secondaryText)
            }

            Spacer()

            // Rechts: Logo/Icon → öffnet TaskListView
            Button(action: { showTaskList = true }) {
                Image("NovaIcon")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 32, height: 32)
                    .foregroundStyle(Theme.Colors.primaryText)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
    }

    // MARK: - Zentrierte Antwort

    private var centerContent: some View {
        ZStack {
            // Blur-Oval für Kontrast (adaptiv)
            Ellipse()
                .fill(Theme.Colors.blurOval)
                .frame(width: 300, height: 400)
                .blur(radius: 70)

            if isThinking {
                ThinkingDots()
                    .transition(.opacity)
            }

            if !responseText.isEmpty && !isThinking {
                Text(displayedAttributedText)
                    .foregroundStyle(Theme.Colors.primaryText)
                    .multilineTextAlignment(.center)
                    .lineSpacing(25 * 0.2)
                    .padding(.horizontal, 36)
                    .opacity(contentVisible ? 1 : 0)
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: isThinking)
    }

    // MARK: - Eingabefeld

    private var inputBar: some View {
        GlassEffectContainer(spacing: 12) {
            HStack(spacing: 10) {
                if isRecording {
                    // Waveform-Animation ersetzt das Textfeld
                    AnimatedVoiceWaveform()
                        .frame(maxWidth: .infinity)
                        .transition(.blurReplace)
                } else {
                    TextField("Sag was du denkst...", text: $inputText, axis: .vertical)
                        .font(Theme.Fonts.body(16))
                        .foregroundStyle(Theme.Colors.primaryText)
                        .lineLimit(1...3)
                        .focused($isInputFocused)
                        .transition(.blurReplace)
                }

                // Action-Button: Mic / Stop / Send
                actionButton
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .glassEffect(
                isRecording
                    ? .regular.tint(Theme.Colors.waveRed.opacity(0.08)).interactive()
                    : .regular.interactive(),
                in: .rect(cornerRadius: 28)
            )
            .glassEffectID("inputBar", in: inputNamespace)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .animation(.spring(duration: 0.5, bounce: 0.05), value: isRecording)
        .animation(.easeInOut(duration: 0.2), value: inputText.isEmpty)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: isRecording)
    }

    /// Rechter Action-Button – morpht zwischen Mic, Stop und Send
    @ViewBuilder
    private var actionButton: some View {
        if isRecording {
            Button(action: stopRecording) {
                Image(systemName: "stop.fill")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(Theme.Colors.waveRed)
                    .clipShape(Circle())
            }
            .transition(.scale.combined(with: .opacity))
        } else if inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            Button(action: startRecording) {
                Image(systemName: "mic")
                    .font(.system(size: 18, weight: .light))
                    .foregroundStyle(Theme.Colors.secondaryText)
            }
            .transition(.scale.combined(with: .opacity))
        } else {
            Button(action: sendMessage) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(Theme.Colors.primaryText)
            }
            .transition(.scale.combined(with: .opacity))
        }
    }

    // MARK: - Aktionen

    private func showWelcome() {
        currentTask = Task {
            try? await Task.sleep(for: .seconds(0.8))
            await typewrite("Sag mir einfach, was du *denkst* – ich kümmere mich um den *Rest*.")
        }
    }

    private func startRecording() {
        withAnimation(.spring(duration: 0.5, bounce: 0.05)) {
            isRecording = true
        }
        isInputFocused = false
        // TODO: Whisper AI Integration – Audio-Aufnahme starten
    }

    private func stopRecording() {
        withAnimation(.spring(duration: 0.5, bounce: 0.05)) {
            isRecording = false
        }
        // TODO: Whisper AI Integration – Audio an Whisper senden,
        //       Transkription in inputText schreiben
    }

    private func sendMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        currentTask?.cancel()
        inputText = ""
        isInputFocused = false

        currentTask = Task {
            withAnimation(.easeOut(duration: 0.3)) {
                contentVisible = false
            }
            try? await Task.sleep(for: .seconds(0.4))

            withAnimation { isThinking = true }
            try? await Task.sleep(for: .seconds(1.2))
            withAnimation { isThinking = false }

            try? await Task.sleep(for: .seconds(0.3))

            await typewrite(demoResponse(for: text))
        }
    }

    private func typewrite(_ text: String) async {
        responseText = text
        visibleCharCount = 0
        contentVisible = true

        // Nur sichtbare Zeichen zählen (ohne *-Marker)
        let plainCount = text.replacingOccurrences(of: "*", with: "").count
        guard plainCount > 0 else { return }

        for i in 1...plainCount {
            if Task.isCancelled { return }
            try? await Task.sleep(for: .milliseconds(25))
            visibleCharCount = i
        }
    }

    private func demoResponse(for input: String) -> String {
        let responses = [
            "Gut, das hab ich mir *notiert*. Soll ich daraus eine *Aufgabe* erstellen?",
            "*Interessant!* Das passt gut zu deinen *Zielen*. Lass uns das weiter durchdenken.",
            "Verstanden. Ich *erinnere* dich daran, wenn es *soweit* ist.",
            "Das klingt nach einem *Plan*. Soll ich das in deine *Aufgaben* aufnehmen?",
            "Guter *Gedanke!* Wie priorisierst du das – eher *heute* oder diese *Woche?*",
        ]
        return responses.randomElement() ?? responses[0]
    }
}

// MARK: - Denkpunkte (zentriert)

struct ThinkingDots: View {
    @State private var animating = false

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .fill(Theme.Colors.primaryText.opacity(0.3))
                    .frame(width: 8, height: 8)
                    .offset(y: animating ? -5 : 5)
                    .animation(
                        .easeInOut(duration: 0.5)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.15),
                        value: animating
                    )
            }
        }
        .onAppear { animating = true }
    }
}

#Preview {
    ChatView()
}
