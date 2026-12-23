import SwiftUI

// MARK: - Card

struct Card<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: Color.black.opacity(0.05), radius: 14, x: 0, y: 6)
    }
}

// MARK: - Entry row

struct EntryRow: View {
    let entry: LedgerEntry
    let accent: AccentTheme

    private var isIncome: Bool { entry.type == .income }

    private var subtitle: String {
        var parts: [String] = []
        if !entry.note.isEmpty { parts.append(entry.category) }
        if !entry.platformName.isEmpty { parts.append(entry.platformName) }
        parts.append(DayLabel.string(for: entry.date))
        return parts.joined(separator: " · ")
    }
    private var tint: Color { isIncome ? accent.color : .red }

    var body: some View {
        HStack(spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(tint.opacity(0.12))
                    .frame(width: 42, height: 42)
                Image(systemName: isIncome ? "arrow.down" : "arrow.up")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(tint)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.note.isEmpty ? entry.category : entry.note)
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(1)
                Text(subtitle)
                    .font(.system(size: 12.5))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Text("\(isIncome ? "+" : "−")\(Money.format(entry.amount))")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(tint)
                .monospacedDigit()
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}

// MARK: - Chip

struct Chip: View {
    let title: String
    let selected: Bool
    let selectedColor: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 13.5, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 13)
                .padding(.vertical, 10)
                .foregroundStyle(selected ? Color.white : Color.primary)
                .background(selected ? selectedColor : Color(.tertiarySystemGroupedBackground),
                            in: Capsule())
                .overlay(
                    Capsule().stroke(Color.primary.opacity(selected ? 0 : 0.08), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .scaleEffect(selected ? 1.04 : 1.0)
        .animation(.spring(response: 0.32, dampingFraction: 0.72), value: selected)
    }
}

// MARK: - Ring (kharcha %)

struct RingView: View {
    let percent: Int

    private var fraction: Double { min(1.0, Double(percent) / 100.0) }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.28), lineWidth: 10)
            Circle()
                .trim(from: 0, to: fraction)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.9, dampingFraction: 0.85), value: fraction)
            VStack(spacing: 1) {
                Text("\(percent)%")
                    .font(.system(size: 19, weight: .bold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
                    .padding(.horizontal, 8)
                    .contentTransition(.numericText())
                Text("kharcha")
                    .font(.system(size: 10.5))
                    .opacity(0.85)
            }
            .foregroundStyle(.white)
        }
        .frame(width: 104, height: 104)
    }
}

// MARK: - Empty state

struct EmptyState: View {
    let symbol: String
    let message: String

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(.secondary)
            Text(message)
                .font(.system(size: 14.5))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
    }
}
