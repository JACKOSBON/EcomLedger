import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: LedgerStore
    @AppStorage("appearanceMode") private var appearanceModeRaw = AppearanceMode.system.rawValue
    @AppStorage("accentTheme") private var accentRaw = AccentTheme.green.rawValue
    @Environment(\.colorScheme) private var colorScheme

    @State private var period: Period = .month
    @State private var appeared = false

    var onEdit: (LedgerEntry) -> Void

    private var accent: AccentTheme { AccentTheme(rawValue: accentRaw) ?? .green }
    private var totals: Totals { store.totals(for: period) }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                header
                periodPicker
                heroCard
                duoCards
                statsCard
                categoryCard
                platformCard
                recentCard
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, 120)
        }
        .background(Color(.systemGroupedBackground))
        .onAppear {
            withAnimation(.spring(response: 0.7, dampingFraction: 0.85)) {
                appeared = true
            }
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 15, style: .continuous)
                    .fill(accent.gradient)
                    .frame(width: 46, height: 46)
                Text("₹")
                    .font(.system(size: 22, weight: .heavy))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("EcomLedger")
                    .font(.system(size: 21, weight: .bold))
                Text("\(DayLabel.string(for: Date())) · Kamaya / Kharcha hisaab")
                    .font(.system(size: 12.5))
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button {
                withAnimation(.easeInOut(duration: 0.35)) {
                    appearanceModeRaw = (colorScheme == .dark
                                         ? AppearanceMode.light
                                         : AppearanceMode.dark).rawValue
                }
            } label: {
                Image(systemName: colorScheme == .dark ? "sun.max.fill" : "moon.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .frame(width: 44, height: 44)
                    .background(Color(.secondarySystemGroupedBackground), in: Circle())
            }
            .buttonStyle(.plain)
        }
        .opacity(appeared ? 1 : 0)
    }

    // MARK: Period

    private var periodPicker: some View {
        HStack(spacing: 4) {
            ForEach(Period.allCases) { p in
                Button {
                    withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                        period = p
                    }
                } label: {
                    Text(p.label)
                        .font(.system(size: 14, weight: .bold))
                        .lineLimit(1)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 11)
                        .foregroundStyle(period == p ? Color.white : Color.secondary)
                        .background(period == p ? accent.color : Color.clear,
                                    in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .background(Color(.secondarySystemGroupedBackground), in: Capsule())
        .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
    }

    // MARK: Hero

    private var heroCard: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 5) {
                Text("NET BACHA")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1.2)
                    .opacity(0.85)
                Text(Money.format(totals.net))
                    .font(.system(size: 38, weight: .heavy))
                    .monospacedDigit()
                    .contentTransition(.numericText())
                    .animation(.spring(response: 0.6, dampingFraction: 0.85), value: totals.net)
                Text(totals.net >= 0
                     ? "Kamaya \(Money.format(totals.income)) − Kharcha \(Money.format(totals.expense))"
                     : "Kharcha kamai se \(Money.format(-totals.net)) zyada hai")
                    .font(.system(size: 13))
                    .opacity(0.88)
            }
            Spacer(minLength: 0)
            RingView(percent: totals.expensePercent)
        }
        .foregroundStyle(.white)
        .padding(24)
        .background(accent.gradient,
                    in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(alignment: .topTrailing) {
            Circle()
                .fill(Color.white.opacity(0.13))
                .frame(width: 180, height: 180)
                .offset(x: 60, y: -85)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .shadow(color: accent.color.opacity(0.35), radius: 22, x: 0, y: 12)
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.7, dampingFraction: 0.85).delay(0.1), value: appeared)
    }

    // MARK: Kamaya / Kharcha

    private var duoCards: some View {
        HStack(spacing: 12) {
            miniCard(title: "Kitna Kamaya", value: totals.income,
                     count: totals.incomeCount, color: accent.color)
            miniCard(title: "Kitna Kharcha", value: totals.expense,
                     count: totals.expenseCount, color: .red)
        }
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.7, dampingFraction: 0.85).delay(0.16), value: appeared)
    }

    private func miniCard(title: String, value: Double, count: Int, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            HStack(spacing: 7) {
                Circle().fill(color).frame(width: 9, height: 9)
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            Text(Money.format(value))
                .font(.system(size: 23, weight: .heavy))
                .foregroundStyle(color)
                .monospacedDigit()
                .contentTransition(.numericText())
                .animation(.spring(response: 0.6, dampingFraction: 0.85), value: value)
            Text(count == 1 ? "1 entry" : "\(count) entries")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
        }
        .padding(17)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 14, x: 0, y: 6)
    }

    // MARK: Category-wise kharcha

    private var categoryCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text("Kharcha kahan gaya")
                    .font(.system(size: 15, weight: .bold))

                let rows = store.expenseByCategory(for: period)
                if rows.isEmpty {
                    Text("Is period me abhi koi kharcha nahi likha.")
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 8)
                } else {
                    ForEach(rows, id: \.category) { row in
                        VStack(spacing: 6) {
                            HStack {
                                Text(row.category)
                                    .font(.system(size: 14, weight: .semibold))
                                Spacer()
                                Text(Money.format(row.amount))
                                    .font(.system(size: 14, weight: .bold))
                                    .monospacedDigit()
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(Color(.tertiarySystemGroupedBackground))
                                    Capsule()
                                        .fill(LinearGradient(colors: [.red, .orange],
                                                             startPoint: .leading,
                                                             endPoint: .trailing))
                                        .frame(width: geo.size.width * CGFloat(fraction(row.amount)))
                                        .animation(.spring(response: 0.8, dampingFraction: 0.85),
                                                   value: row.amount)
                                }
                            }
                            .frame(height: 7)
                        }
                    }
                }
            }
        }
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.7, dampingFraction: 0.85).delay(0.22), value: appeared)
    }

    private func fraction(_ amount: Double) -> Double {
        guard totals.expense > 0 else { return 0 }
        return amount / totals.expense
    }

    // MARK: Roz ka average + kul entries

    private var periodDays: Int {
        let cal = Calendar.current
        switch period {
        case .today:
            return 1
        case .week:
            let weekday = cal.component(.weekday, from: Date())
            return max(1, weekday - cal.firstWeekday + 1)
        case .month:
            return max(1, cal.component(.day, from: Date()))
        case .all:
            guard let first = store.entries.map(\.date).min() else { return 1 }
            let days = cal.dateComponents([.day], from: cal.startOfDay(for: first),
                                          to: cal.startOfDay(for: Date())).day ?? 0
            return max(1, days + 1)
        }
    }

    private var statsCard: some View {
        Card {
            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Roz ka average net")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(Money.format(totals.net / Double(periodDays)))
                        .font(.system(size: 19, weight: .heavy))
                        .foregroundStyle(totals.net >= 0 ? accent.color : Color.red)
                        .monospacedDigit()
                }
                Spacer()
                Divider().frame(height: 38)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Kul entries")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text("\(totals.incomeCount + totals.expenseCount)")
                        .font(.system(size: 19, weight: .heavy))
                        .monospacedDigit()
                }
                Spacer()
                Divider().frame(height: 38)
                VStack(alignment: .leading, spacing: 4) {
                    Text("Return charge")
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(Money.format(store.returnChargeTotal(for: period)))
                        .font(.system(size: 19, weight: .heavy))
                        .foregroundStyle(.red)
                        .monospacedDigit()
                }
            }
        }
    }

    // MARK: Platform-wise hisaab

    @ViewBuilder
    private var platformCard: some View {
        let rows = store.platformTotals(for: period)
        if !rows.isEmpty {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Platform-wise hisaab")
                        .font(.system(size: 15, weight: .bold))
                    ForEach(rows, id: \.platform) { row in
                        HStack(spacing: 10) {
                            Text(row.platform)
                                .font(.system(size: 14.5, weight: .bold))
                                .frame(width: 86, alignment: .leading)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Kamaya \(Money.format(row.income))")
                                    .font(.system(size: 12.5))
                                    .foregroundStyle(accent.color)
                                Text("Kharcha \(Money.format(row.expense))")
                                    .font(.system(size: 12.5))
                                    .foregroundStyle(.red)
                            }
                            Spacer()
                            Text(Money.format(row.net))
                                .font(.system(size: 15, weight: .heavy))
                                .foregroundStyle(row.net >= 0 ? accent.color : Color.red)
                                .monospacedDigit()
                        }
                        if row.platform != rows.last?.platform {
                            Divider()
                        }
                    }
                }
            }
        }
    }

    // MARK: Recent

    private var recentCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text("Haal ki entries")
                    .font(.system(size: 15, weight: .bold))

                let recent = Array(store.sorted.prefix(5))
                if recent.isEmpty {
                    EmptyState(symbol: "doc.text",
                               message: "Abhi koi entry nahi hai.\nNeeche + dabao aur pehli kamai ya kharcha likho.")
                } else {
                    ForEach(recent) { entry in
                        Button {
                            onEdit(entry)
                        } label: {
                            EntryRow(entry: entry, accent: accent)
                        }
                        .buttonStyle(.plain)
                        if entry.id != recent.last?.id {
                            Divider()
                        }
                    }
                }
            }
        }
        .opacity(appeared ? 1 : 0)
        .animation(.spring(response: 0.7, dampingFraction: 0.85).delay(0.28), value: appeared)
    }
}
