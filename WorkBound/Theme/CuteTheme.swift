import SwiftUI
import WorkBoundShared

/// Soft pink “cute” styling for the main app (colors also in `WorkBoundAppearance`).
enum CuteTheme {
    static let backgroundTop = WorkBoundAppearance.backgroundTop
    static let backgroundBottom = Color(red: 1.0, green: 0.93, blue: 0.96)
    static let accent = WorkBoundAppearance.accent
    static let accentMuted = Color(red: 0.99, green: 0.88, blue: 0.92)
    static let accentDeep = WorkBoundAppearance.accentDeep
    static let textPrimary = Color(red: 0.42, green: 0.30, blue: 0.36)
    static let textSecondary = WorkBoundAppearance.textSecondary
    static let cardBackground = Color(red: 1.0, green: 0.99, blue: 0.995)
    static let overtime = WorkBoundAppearance.overtime
    static let heartAccent = Color(red: 0.95, green: 0.55, blue: 0.70)

    static let backgroundGradient = LinearGradient(
        colors: [backgroundTop, backgroundBottom],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

struct CuteScreenBackground: View {
    var body: some View {
        CuteTheme.backgroundGradient
            .ignoresSafeArea()
    }
}

struct CuteCard<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(CuteTheme.cardBackground)
                    .shadow(color: CuteTheme.accent.opacity(0.35), radius: 12, x: 0, y: 6)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(CuteTheme.accent.opacity(0.25), lineWidth: 1)
            }
    }
}

struct CutePrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .rounded).weight(.semibold))
            .foregroundStyle(.white)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [CuteTheme.accent, CuteTheme.accentDeep],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: CuteTheme.accentDeep.opacity(0.35), radius: 8, y: 4)
            }
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

struct CuteSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .rounded).weight(.semibold))
            .foregroundStyle(CuteTheme.accentDeep)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(CuteTheme.accentMuted.opacity(0.6))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(CuteTheme.accent.opacity(0.45), lineWidth: 1.5)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct CuteSoftButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .rounded).weight(.medium))
            .foregroundStyle(CuteTheme.textSecondary)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.7))
            }
            .overlay {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(CuteTheme.accent.opacity(0.2), lineWidth: 1)
            }
    }
}
