//
//  TaskListView.swift
//  Nova
//
//  Aufgabenliste im "Second Brain"-Stil.
//  Referenz: Minimalistisch, weiß, farbige linke Ränder,
//  quadratische Checkboxen, Filter-Pills.
//

import SwiftUI

struct TaskListView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var tasks: [TaskItem] = TaskListView.demoTasks
    @State private var selectedFilter: TaskCategory? = nil
    @State private var showAddTask = false

    // MARK: - Gefilterte Tasks

    private var filteredTasks: [TaskItem] {
        guard let filter = selectedFilter else { return tasks }
        return tasks.filter { $0.category == filter }
    }

    private var todayTasks: [TaskItem] {
        filteredTasks.filter { $0.isToday }
    }

    private var openTasks: [TaskItem] {
        filteredTasks.filter { !$0.isToday }
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {
            header
            filterBar
            taskList
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.background)
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: -2) {
                Text("Nova")
                    .font(Theme.Fonts.displayBold(36))
                    .foregroundStyle(Theme.Colors.primaryText)

                Text("Jim's Second Brain")
                    .font(Theme.Fonts.body(15))
                    .foregroundStyle(Theme.Colors.secondaryText)
            }

            Spacer()

            // Zurück zur Chat-Seite (Nova-Icon)
            Button(action: { dismiss() }) {
                Image("NovaIcon")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 32, height: 32)
                    .foregroundStyle(Theme.Colors.primaryText)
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
                        count: tasks.count,
                        color: Theme.Colors.primaryText,
                        isSelected: selectedFilter == nil
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedFilter = nil
                        }
                    }

                    // Kategorie-Pills
                    ForEach(TaskCategory.allCases) { category in
                        let count = tasks.filter { $0.category == category }.count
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
        .padding(.bottom, 20)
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

    // MARK: - Aufgabenliste

    private var taskList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                // Heute-Sektion
                if !todayTasks.isEmpty {
                    sectionHeader("Heute")
                    ForEach(todayTasks) { task in
                        todayTaskRow(task)
                    }
                }

                // Offen-Sektion
                if !openTasks.isEmpty {
                    sectionHeader("Offen")
                    ForEach(openTasks) { task in
                        openTaskRow(task)
                    }
                }
            }
            .padding(.bottom, 40)
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(Theme.Fonts.display(22))
            .foregroundStyle(Theme.Colors.primaryText)
            .padding(.horizontal, 24)
            .padding(.top, 20)
            .padding(.bottom, 8)
    }

    // MARK: - Today Task Row (mit Zeitangabe + farbigem Rand)

    private func todayTaskRow(_ task: TaskItem) -> some View {
        HStack(spacing: 0) {
            // Farbiger linker Rand (3px – aus CLAUDE.md)
            RoundedRectangle(cornerRadius: 1.5)
                .fill(task.category.color)
                .frame(width: 3, height: 44)
                .padding(.trailing, 14)

            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(Theme.Fonts.bodyMedium(16))
                    .foregroundStyle(Theme.Colors.primaryText)

                if let time = task.formattedTime {
                    Text(time)
                        .font(Theme.Fonts.body(12))
                        .foregroundStyle(task.category.color)
                }
            }

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 10)
    }

    // MARK: - Open Task Row (mit Checkbox)

    private func openTaskRow(_ task: TaskItem) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                if let index = tasks.firstIndex(where: { $0.id == task.id }) {
                    tasks[index].isCompleted.toggle()
                }
            }
        } label: {
            HStack(spacing: 14) {
                // Quadratische Checkbox (border-radius: 4px – aus CLAUDE.md)
                RoundedRectangle(cornerRadius: 4)
                    .stroke(task.isCompleted ? task.category.color : Theme.Colors.separator, lineWidth: 1.5)
                    .background(
                        RoundedRectangle(cornerRadius: 4)
                            .fill(task.isCompleted ? task.category.color : Color.clear)
                    )
                    .frame(width: 20, height: 20)
                    .overlay {
                        if task.isCompleted {
                            Image(systemName: "checkmark")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }

                Text(task.title)
                    .font(Theme.Fonts.body(16))
                    .foregroundStyle(
                        task.isCompleted
                            ? Theme.Colors.secondaryText
                            : Theme.Colors.primaryText
                    )
                    .strikethrough(task.isCompleted, color: Theme.Colors.secondaryText)

                Spacer()
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 10)
        }
    }

    // MARK: - Demo-Daten

    static var demoTasks: [TaskItem] {
        let cal = Calendar.current
        let now = Date()

        return [
            // Heute
            TaskItem(
                title: "Blumen kaufen",
                category: .life,
                scheduledTime: cal.date(bySettingHour: 10, minute: 0, second: 0, of: now)
            ),
            TaskItem(
                title: "Meeting",
                category: .business,
                scheduledTime: cal.date(bySettingHour: 11, minute: 0, second: 0, of: now)
            ),
            TaskItem(
                title: "Reels filmen",
                category: .content,
                scheduledTime: cal.date(bySettingHour: 14, minute: 0, second: 0, of: now)
            ),

            // Offen (kein scheduledTime → nicht "Heute")
            TaskItem(title: "Urlaub planen", category: .life),
            TaskItem(title: "Content planen", category: .content),
            TaskItem(title: "Reel schneiden", category: .content, isCompleted: true),
            TaskItem(title: "Schreiben", category: .life),
        ]
    }
}

#Preview {
    TaskListView()
}
