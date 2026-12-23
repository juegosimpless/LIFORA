import SwiftUI
import SwiftData

/// Temporizador basado en fechas persistidas (endDate), no en decrementos por segundo.
@Observable final class FocusTimerModel {
    private let defaults = UserDefaults.standard
    private let kEnd = "focus.endDate", kStart = "focus.startDate", kDur = "focus.duration"
    var duration: Int = 25 * 60
    var startDate: Date?
    var endDate: Date?

    init() {   // recuperación tras cierre de la app
        if let e = defaults.object(forKey: kEnd) as? Date, let s = defaults.object(forKey: kStart) as? Date {
            endDate = e; startDate = s; duration = defaults.integer(forKey: kDur)
        }
    }
    var isRunning: Bool { endDate != nil }
    func remaining(at now: Date) -> Int { max(0, Int((endDate ?? now).timeIntervalSince(now).rounded(.up))) }

    func start(minutes: Int, now: Date = Date()) {
        duration = minutes * 60; startDate = now; endDate = now.addingTimeInterval(Double(duration))
        defaults.set(endDate, forKey: kEnd); defaults.set(startDate, forKey: kStart); defaults.set(duration, forKey: kDur)
    }
    /// Devuelve segundos realmente concentrados y limpia el estado.
    func finish(now: Date = Date()) -> (start: Date, seconds: Int)? {
        defer { startDate = nil; endDate = nil
                [kEnd, kStart, kDur].forEach { defaults.removeObject(forKey: $0) } }
        guard let s = startDate, let e = endDate else { return nil }
        let secs = Int(min(now, e).timeIntervalSince(s))
        return secs > 0 ? (s, secs) : nil
    }
}

struct FocusView: View {
    @Environment(\.modelContext) private var context
    @State private var model = FocusTimerModel()
    @State private var minutes = 25
    @Query(sort: \FocusSession.startedAt, order: .reverse) private var sessions: [FocusSession]

    var body: some View {
        VStack(spacing: 24) {
            TimelineView(.periodic(from: .now, by: 1)) { ctx in
                let rem = model.isRunning ? model.remaining(at: ctx.date) : minutes * 60
                let total = Double(model.isRunning ? model.duration : minutes * 60)
                ZStack {
                    Circle().stroke(Theme.primary.opacity(0.15), lineWidth: 14)
                    Circle().trim(from: 0, to: total > 0 ? 1 - Double(rem) / total : 0)
                        .stroke(Theme.primary, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text(String(format: "%02d:%02d", rem / 60, rem % 60))
                        .font(.system(size: 56, weight: .semibold, design: .rounded)).monospacedDigit()
                }
                .frame(width: 260, height: 260)
                .onChange(of: rem) { _, new in
                    if model.isRunning && new == 0 { complete() }
                }
            }
            if !model.isRunning {
                Stepper("Duración: \(minutes) min", value: $minutes, in: 5...120, step: 5).padding(.horizontal)
                Button("Iniciar") { model.start(minutes: minutes) }.buttonStyle(.borderedProminent)
            } else {
                Button("Finalizar") { complete() }.buttonStyle(.bordered)
            }
            if sessions.isEmpty {
                Text("Reserva unos minutos para concentrarte y registra tu primera sesión.")
                    .font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center).padding(.horizontal)
            } else {
                Text("Sesiones registradas: \(sessions.count)").font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Concentración")
        .tint(Theme.primary)
    }

    private func complete() {
        if let r = model.finish() { context.insert(FocusSession(startedAt: r.start, seconds: r.seconds)) }
    }
}
