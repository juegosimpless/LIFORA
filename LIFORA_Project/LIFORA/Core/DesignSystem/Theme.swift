import SwiftUI

enum Theme {
    static let primary = Color(red: 0.43, green: 0.30, blue: 0.85)   // violeta
    static let secondary = Color(red: 0.25, green: 0.30, blue: 0.75) // índigo
    static let success = Color(red: 0.10, green: 0.65, blue: 0.45)   // esmeralda
    static let warning = Color(red: 0.95, green: 0.65, blue: 0.10)   // ámbar
    static let danger = Color(red: 0.85, green: 0.30, blue: 0.30)    // rojo suave
    static let spacing: CGFloat = 16
    static let radius: CGFloat = 16
}

struct Card<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(Theme.spacing)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.background.secondary, in: RoundedRectangle(cornerRadius: Theme.radius))
    }
}

struct ProgressRing: View {
    let progress: Double
    var body: some View {
        ZStack {
            Circle().stroke(Theme.primary.opacity(0.15), lineWidth: 12)
            Circle().trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(Theme.primary, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text(progress, format: .percent.precision(.fractionLength(0))).font(.title2.bold())
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Progreso diario"))
        .accessibilityValue(Text(progress, format: .percent.precision(.fractionLength(0))))
    }
}
