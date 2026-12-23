import SwiftUI
import SwiftData

struct TasksView: View {
    @Environment(\.modelContext) private var context
    @Query(filter: #Predicate<TaskItem> { !$0.isArchived }, sort: \TaskItem.createdAt, order: .reverse)
    private var tasks: [TaskItem]
    @State private var showNew = false
    @State private var search = ""

    private var filtered: [TaskItem] {
        search.isEmpty ? tasks : tasks.filter {
            $0.title.localizedCaseInsensitiveContains(search) || $0.notes.localizedCaseInsensitiveContains(search)
        }
    }

    var body: some View {
        List {
            ForEach(filtered) { t in
                HStack {
                    Button {
                        t.completedAt = t.isCompleted ? nil : Date()
                    } label: {
                        Image(systemName: t.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(t.isCompleted ? Theme.success : .secondary)
                    }.buttonStyle(.plain)
                    .accessibilityLabel(Text(t.isCompleted ? "Marcar como pendiente" : "Marcar como completada"))
                    VStack(alignment: .leading) {
                        Text(t.title).strikethrough(t.isCompleted)
                        if let d = t.dueDate { Text(d, format: .dateTime.day().month().hour().minute()).font(.caption).foregroundStyle(.secondary) }
                    }
                }
                .swipeActions {
                    Button(role: .destructive) { context.delete(t) } label: { Label("Eliminar", systemImage: "trash") }
                    Button { t.isArchived = true } label: { Label("Archivar", systemImage: "archivebox") }.tint(Theme.secondary)
                }
            }
        }
        .overlay {
            if tasks.isEmpty {
                ContentUnavailableView("Sin tareas", systemImage: "checklist",
                    description: Text("Tu día está despejado. Añade una tarea para empezar a organizarte."))
            }
        }
        .searchable(text: $search)
        .navigationTitle("Tareas")
        .toolbar { Button { showNew = true } label: { Image(systemName: "plus") }.accessibilityLabel(Text("Nueva tarea")) }
        .sheet(isPresented: $showNew) { NewTaskSheet() }
    }
}

struct NewTaskSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var hasDue = false
    @State private var due = Date()
    @State private var priority = TaskPriority.none

    var body: some View {
        NavigationStack {
            Form {
                TextField("Título", text: $title)
                Toggle("Fecha límite", isOn: $hasDue)
                if hasDue { DatePicker("Fecha", selection: $due) }
                Picker("Prioridad", selection: $priority) {
                    ForEach(TaskPriority.allCases) { Text($0.title).tag($0) }
                }
            }
            .navigationTitle("Nueva tarea")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") {
                        context.insert(TaskItem(title: title.trimmingCharacters(in: .whitespaces),
                                                dueDate: hasDue ? due : nil, priority: priority))
                        dismiss()
                    }.disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
