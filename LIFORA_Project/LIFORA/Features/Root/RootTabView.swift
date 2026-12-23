import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            NavigationStack { TodayView() }.tabItem { Label("Hoy", systemImage: "sun.max") }
            NavigationStack { TasksView() }.tabItem { Label("Tareas", systemImage: "checklist") }
            NavigationStack { HabitsView() }.tabItem { Label("Hábitos", systemImage: "flame") }
            NavigationStack { FocusView() }.tabItem { Label("Concentración", systemImage: "timer") }
        }
        .tint(Theme.primary)
    }
}
