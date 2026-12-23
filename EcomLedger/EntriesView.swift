import SwiftUI

struct EntriesView: View {
    @EnvironmentObject private var store: LedgerStore
    @AppStorage("accentTheme") private var accentRaw = AccentTheme.green.rawValue

    @State private var filter: EntryType? = nil

    var onEdit: (LedgerEntry) -> Void

    private var accent: AccentTheme { AccentTheme(rawValue: accentRaw) ?? .green }

    private var filtered: [LedgerEntry] {
        store.sorted.filter { filter == nil || $0.type == filter }
    }

    private var grouped: [(day: Date, entries: [LedgerEntry])] {
        let cal = Calendar.current
        let dict = Dictionary(grouping: filtered) { cal.startOfDay(for: $0.date) }
        return dict
            .map { (day: $0.key, entries: $0.value) }
            .sorted { $0.day > $1.day }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Chip(title: "Sab", selected: filter == nil, selectedColor: accent.color) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { filter = nil }
                }
                Chip(title: "Kamaya", selected: filter == .income, selectedColor: accent.color) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { filter = .income }
                }
                Chip(title: "Kharcha", selected: filter == .expense, selectedColor: .red) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { filter = .expense }
                }
                Spacer()
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 6)

            if filtered.isEmpty {
                ScrollView {
                    EmptyState(symbol: "doc.text",
                               message: "Yahan abhi kuch nahi hai.\n+ se entry add karo.")
                        .padding(.top, 60)
                }
            } else {
                List {
                    ForEach(grouped, id: \.day) { group in
                        Section {
                            ForEach(group.entries) { entry in
                                Button {
                                    onEdit(entry)
                                } label: {
                                    EntryRow(entry: entry, accent: accent)
                                }
                                .buttonStyle(.plain)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        withAnimation(.spring(response: 0.45, dampingFraction: 0.85)) {
                                            store.delete(entry)
                                        }
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        } header: {
                            Text(DayLabel.string(for: group.day))
                                .font(.system(size: 12.5, weight: .bold))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .listStyle(.insetGrouped)
                .scrollContentBackground(.hidden)
                .contentMargins(.bottom, 110, for: .scrollContent)
            }
        }
        .background(Color(.systemGroupedBackground))
        .animation(.spring(response: 0.45, dampingFraction: 0.85), value: filtered.count)
    }
}
