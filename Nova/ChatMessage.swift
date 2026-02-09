//
//  ChatMessage.swift
//  Nova
//
//  Datenmodell für eine einzelne Chat-Nachricht.
//

import Foundation

struct ChatMessage: Identifiable, Equatable {
    let id: UUID
    let content: String
    let isFromNova: Bool
    let timestamp: Date

    init(content: String, isFromNova: Bool, timestamp: Date = Date()) {
        self.id = UUID()
        self.content = content
        self.isFromNova = isFromNova
        self.timestamp = timestamp
    }
}
