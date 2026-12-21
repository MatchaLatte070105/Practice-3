import SwiftUI

enum FoxTheme {
    static let bg = Color(red: 0.99, green: 0.98, blue: 0.95)          // Warm Cream
    static let cardBg = Color(red: 1.00, green: 0.96, blue: 0.91)      // Pale Orange
    static let border = Color(red: 0.98, green: 0.61, blue: 0.27)      // Soft Orange
    static let textDark = Color(red: 0.35, green: 0.20, blue: 0.10)    // Deep Warm Brown
    static let orangePrimary = Color(red: 0.91, green: 0.44, blue: 0.14)
    static let lightOrange = Color(red: 1.00, green: 0.90, blue: 0.80)
}

struct FoxCard<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        content
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(FoxTheme.cardBg)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(FoxTheme.border, lineWidth: 2)
                    )
            )
    }
}

struct FoxBadge: View {
    let isTracking: Bool
    let isSimulating: Bool

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "sparkles")
                .font(.caption.weight(.bold))
                .foregroundStyle(FoxTheme.orangePrimary)
            Text(isSimulating ? "Simulating A → B" : (isTracking ? "Tracking Active" : "Not Tracking"))
                .font(.system(.subheadline, design: .rounded).weight(.bold))
                .foregroundStyle(FoxTheme.textDark)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            Capsule()
                .fill(FoxTheme.cardBg)
                .overlay(Capsule().stroke(FoxTheme.border, lineWidth: 1.5))
        )
    }
}

struct FoxTelemetryRow: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 3) {
                Text(title)
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(FoxTheme.textDark.opacity(0.7))
                Image(systemName: "star.fill")
                    .font(.system(size: 8))
                    .foregroundStyle(FoxTheme.border)
            }
            Text(value)
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(FoxTheme.textDark)
                .monospacedDigit()
        }
    }
}
