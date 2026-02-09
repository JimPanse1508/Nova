//
//  EntryItem.swift
//  Nova
//
//  Datenmodell für einen Eintrag im Second Brain.
//  Jeder Eintrag hat Titel, Beschreibung, Transkript, Datum und Kategorie.
//

import Foundation
import SwiftUI
import SwiftData

@Model
final class EntryItem {
    var id: UUID
    var title: String
    var entryDescription: String
    var transcript: String
    var category: TaskCategory
    var createdAt: Date

    init(
        title: String,
        description: String,
        transcript: String = "",
        category: TaskCategory,
        createdAt: Date = Date()
    ) {
        self.id = UUID()
        self.title = title
        self.entryDescription = description
        self.transcript = transcript
        self.category = category
        self.createdAt = createdAt
    }

    /// Formatiertes Datum (z.B. "Mo, 12.11.2025")
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "de_DE")
        formatter.dateFormat = "EE, dd.MM.yyyy"
        return formatter.string(from: createdAt)
    }

    /// Langes Datum für Detailansicht (z.B. "Montag, 12. November 2025 · 14:30")
    var formattedDateLong: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "de_DE")
        formatter.dateFormat = "EEEE, d. MMMM yyyy · HH:mm"
        return formatter.string(from: createdAt)
    }
}
