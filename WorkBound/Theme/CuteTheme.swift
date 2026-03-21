import SwiftUI
import WorkBoundShared

/// High-contrast “task timer” styling: lavender canvas, black / white blocks.
enum CuteTheme {
    static let backgroundTop = WorkBoundAppearance.lavender
    static let backgroundBottom = WorkBoundAppearance.lavenderDeep
    static let accent = WorkBoundAppearance.purpleAccent
    static let accentMuted = WorkBoundAppearance.lavenderDeep
    static let accentDeep = WorkBoundAppearance.surfaceBlack
    static let textPrimary = WorkBoundAppearance.textOnLavender
    static let textSecondary = WorkBoundAppearance.textMutedOnLavender
    static let cardBackground = WorkBoundAppearance.surfaceWhite
    static let overtime = WorkBoundAppearance.overtime
    static let heartAccent = WorkBoundAppearance.purpleAccent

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
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(CuteTheme.cardBackground)
                    .shadow(color: Color.black.opacity(0.08), radius: 16, x: 0, y: 8)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .stroke(Color.black.opacity(0.06), lineWidth: 1)
            }
    }
}

struct CutePrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, design: .default).weight(.heavy))
            .textCase(.uppercase)
            .foregroundStyle(Color.white)
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(CuteTheme.accentDeep)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct CuteSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .default).weight(.heavy))
            .textCase(.uppercase)
            .foregroundStyle(CuteTheme.accentDeep)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.white)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(Color.black.opacity(0.9), lineWidth: 2)
            }
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}

struct CuteSoftButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.subheadline, design: .default).weight(.bold))
            .foregroundStyle(CuteTheme.overtime)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white)
            }
            .overlay {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(CuteTheme.overtime.opacity(0.5), lineWidth: 1.5)
            }
    }
}
