//
//  TaskItem.swift
//  Nova
//
//  Datenmodell für eine Aufgabe im Second Brain.
//  Kategorien: life, business, content (aus CLAUDE.md)
//

import Foundation
import SwiftUI
import SwiftData

// MARK: - Kategorie

enum TaskCategory: String, CaseIterable, Identifiable, Codable {
    case life
    case business
    case content

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .life: return "Leben"
        case .business: return "Business"
        case .content: return "Content"
        }
    }

    var color: Color {
        switch self {
        case .life: return Theme.Colors.life
        case .business: return Theme.Colors.business
        case .content: return Theme.Colors.content
        }
    }
}

// MARK: - Aufgabe

@Model
final class TaskItem {
    var id: UUID
    var title: String
    var category: TaskCategory
    var isCompleted: Bool
    var scheduledTime: Date?

    init(
        title: String,
        category: TaskCategory,
        isCompleted: Bool = false,
        scheduledTime: Date? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.category = category
        self.isCompleted = isCompleted
        self.scheduledTime = scheduledTime
    }

    /// Ist die Aufgabe für heute geplant?
    var isToday: Bool {
        guard let time = scheduledTime else { return false }
        return Calendar.current.isDateInToday(time)
    }

    /// Formatierte Uhrzeit (z.B. "Heute, 10:00")
    var formattedTime: String? {
        guard let time = scheduledTime else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "de_DE")
        if Calendar.current.isDateInToday(time) {
            formatter.dateFormat = "'Heute,' H:mm"
        } else {
            formatter.dateFormat = "EEEE, H:mm"
        }
        return formatter.string(from: time)
    }
}
