import SwiftUI

/// Black & white + single Apple-blue accent. Flat, no gradients.
extension Color {
    static let lineupAccent = Color(red: 0.0, green: 122.0/255.0, blue: 1.0) // #007AFF
    static let lineupBackground = Color(uiColor: .systemBackground)
    static let lineupCard = Color(uiColor: .secondarySystemBackground)
}

struct LineupBackground: View {
    var body: some View {
        Color.lineupBackground.ignoresSafeArea()
    }
}

struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(Color.lineupCard)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

extension View {
    func lineupCard() -> some View { modifier(CardModifier()) }

    func prominentButton() -> some View {
        self
            .foregroundStyle(.white)
            .background(Color.lineupAccent)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark
    var id: String { rawValue }
    var label: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

enum Haptics {
    static func success() {
        #if os(iOS)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        #endif
    }
    static func tap() {
        #if os(iOS)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        #endif
    }
}
