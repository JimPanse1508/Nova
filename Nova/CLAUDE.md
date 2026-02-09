# Nova - Second Brain

## Vision

Klon der [Nova - Second Brain](https://apps.apple.com/de/app/nova-second-brain/id6755164233) App.
Persönliche Assistentin als native App für iPhone (+ macOS/visionOS): Du redest mit Nova (Text oder Sprache),
sie organisiert deine Gedanken, extrahiert Tasks & Erinnerungen, und kennt deine Ziele.
Tagline: "Sag was du denkst - Nova kümmert sich um den Rest."

## Tech Stack

SwiftUI · Xcode · Native iOS/macOS/visionOS
KI: Anthropic Claude API (claude-sonnet-4-20250514) · STT: OpenAI Whisper API
State: SwiftUI @State/@Observable · Storage: lokal · Deployment: App Store
Fonts: EB Garamond (Headlines) + Inter (UI) · Icons: SF Symbols

## Entscheidungen

- **Nur Deutsch** – UI, KI-Antworten, Datums-Formate ("Mo, 12.11.2025 · 14:30")
- **iPhone-First** – Native iOS App, Safe Area Insets, auch macOS/visionOS Support
- **Kein Login** – rein lokal, keine Accounts
- **API Keys:** Nutzer-Keys in Einstellungen (lokal gespeichert)
- **KI-Ton:** Du-Form, ermutigend, bezieht Einträge auf Nutzer-Ziele aus Onboarding

## Design-Prinzipien

Ultra-minimalistisch, iOS-nativ. Orientiert an Apple HIG.
- Reinweiß (#FFFFFF) – kein Grau, kein Off-White
- Flache Listen, keine Karten/Boxen – nur subtile Trennlinien (#E5E5EA)
- Farbige linke Ränder (3px) = Kategorie-Zuordnung (Leben: #FF6B6B, Business: #34C759, Content: #007AFF)
- Quadratische Checkboxen (radius: 4px) in Kategorie-Farbe – NICHT rund
- Serif (EB Garamond) für Titel & Headlines, Sans (Inter) für alles andere
- Filter-Pills: rounded-full, Kategorie-Farbe als BG, weiße Schrift
- Chat-Bubbles: Nova = #F2F2F7, User = #000000
- So wenig UI-Chrome wie möglich

## Vibe

1. **Keep it simple** – Weniger Features, die gut funktionieren
2. **Ship early** – Erst die Basis, dann erweitern
3. **Have fun** – Kein Spaß → anders machen
4. **Mobile-First** – Sieht aus wie native iPhone App
5. **Code = verständlich** – Nicht clever, Copy-Paste friendly

## Implementierungs-Phasen

### Phase 1 — Fundament: Datenpersistenz ⬜
Aktuell sind alle Einträge und Tasks hardcoded als Demo-Daten.
- [ ] SwiftData `@Query` in Views einbauen (EntriesView, TaskListView)
- [ ] Echte Save-Operationen für TaskItem & EntryItem
- [ ] ChatMessage zu `@Model` upgraden + persistieren
- [ ] Demo-Daten durch echte Datenbank-Abfragen ersetzen
- [ ] CRUD-Operationen: Erstellen, Bearbeiten, Löschen von Einträgen & Tasks

### Phase 2 — Claude API Integration ⬜
Das Herzstück der App – echte KI-Antworten statt hardcoded Demo-Responses.
- [ ] API-Client Service bauen (`ClaudeAPIService`)
- [ ] API-Key aus Settings (`@AppStorage`) lesen
- [ ] Streaming-Responses für Typewriter-Effekt
- [ ] System-Prompt definieren (deutsch, empathisch, strukturiert, mit Nutzer-Zielen)
- [ ] Konversations-History als Kontext mitschicken
- [ ] Error-Handling: kein Key, Rate-Limit, Netzwerk-Fehler

### Phase 3 — Whisper Speech-to-Text ⬜
Voice-UI (Waveform, Record-Button) existiert – aber es wird nichts aufgenommen.
- [ ] AVFoundation Audio-Capture einbauen
- [ ] Audio an OpenAI Whisper API senden
- [ ] Transkription → Chat-Eingabefeld
- [ ] Recording-States: idle → recording → transcribing → done
- [ ] Berechtigungen: Mikrofon-Zugriff (Info.plist)

### Phase 4 — Intelligente Verarbeitung ⬜
Der "Second Brain"-Teil: Nova extrahiert automatisch Tasks & Einträge aus Gesprächen.
- [ ] Strukturiertes Ausgabeformat in Claude-Prompt (z.B. JSON-Blöcke)
- [ ] Parser für Claude-Responses → TaskItems & EntryItems erstellen
- [ ] Automatische Kategorie-Zuordnung (Leben/Business/Content)
- [ ] Einträge mit Chat-Konversation verknüpfen (Transcript speichern)
- [ ] Task-Scheduling: Zeitpunkte aus natürlicher Sprache extrahieren

### Phase 5 — Onboarding & Personalisierung ⬜
Nutzer-Ziele fließen in den Claude System-Prompt für personalisierte Antworten.
- [ ] Onboarding-Flow UI (Lebensbereiche & Ziele abfragen)
- [ ] Ziele persistent speichern (SwiftData oder @AppStorage)
- [ ] Ziele in Claude System-Prompt einbauen
- [ ] Eigene Kategorien aus Onboarding-Lebensbereichen generieren
- [ ] Optional: Ziele in Settings nachträglich bearbeiten

### Phase 6 — Notifications & Polish ⬜
Feinschliff und die letzten Features für eine runde App.
- [ ] LocalNotifications für tägliche Briefings
- [ ] Notification-Settings aus SettingsView verdrahten
- [ ] Offline-Modus / Graceful API-Failure
- [ ] Loading-States & Skeleton-Screens
- [ ] App Store Vorbereitung (Privacy Policy, Screenshots, etc.)

## Memory

_Hier sammeln sich Learnings, Konventionen und Fehler die nicht wiederholt werden sollen._

- Checkbox: Immer `cornerRadius: 4` (quadratisch), nie `Capsule()`/rund
- Kategorien kommen aus dem Onboarding (Lebensbereiche → werden zu Kategorien)
- Nutzer-Ziele fließen in den Claude System-Prompt ein (Kontext-Personalisierung)
