//
//  NovaApp.swift
//  Nova
//
//  Created by jim Obereigner on 07.02.26.
//

import SwiftUI
import SwiftData

@main
struct NovaApp: App {
    @AppStorage("darkMode") private var darkMode = false

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(darkMode ? .dark : .light)
        }
        .modelContainer(for: [TaskItem.self, EntryItem.self])
    }
}
