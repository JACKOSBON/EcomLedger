import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: LedgerStore
    @State private var selectedTab = 0
    @State private var showingAdd = false

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView(showingAdd: $showingAdd)
                .tabItem { Label("Overview", systemImage: "square.grid.2x2.fill") }
                .tag(0)
            EntriesView(showingAdd: $showingAdd)
                .tabItem { Label("Entries", systemImage: "list.bullet.rectangle") }
                .tag(1)
            ReportsView()
                .tabItem { Label("Reports", systemImage: "chart.bar.fill") }
                .tag(2)
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape.fill") }
                .tag(3)
        }
        .tint(.indigo)
        .sheet(isPresented: $showingAdd) { AddEntryView() }
    }
}

struct DashboardView: View {
    @EnvironmentObject private var store: LedgerStore
    @Binding var showingAdd: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Your business, clearly.")
                            .font(.subheadline).foregroundStyle(.secondary)
                        Text("Overview").font(.largeTitle.bold())
                    }
                    HStack(spacing: 12) {
                        MetricCard(title: "Net sales", value: store.netRevenue.inr, icon: "arrow.down.left", color: .blue)
                        MetricCard(title: "Est. profit", value: store.estimatedProfit.inr, icon: "chart.line.uptrend.xyaxis", color: store.estimatedProfit >= 0 ? .green : .red)
                    }
                    HStack(spacing: 12) {
                        MetricCard(title: "Total sales", value: store.totalSales.inr, icon: "bag.fill", color: .indigo)
                        MetricCard(title: "Expenses", value: store.totalExpenses.inr, icon: "creditcard.fill", color: .orange)
                    }
                    HStack {
                        Text("Recent activity").font(.title3.bold())
                        Spacer()
                        Button("Add entry") { showingAdd = true }
                            .font(.subheadline.weight(.semibold))
                    }
                    if store.entries.isEmpty {
                        EmptyState()
                    } else {
                        ForEach(Array(store.entries.prefix(5))) { entry in
                            EntryRow(entry: entry)
                        }
                    }
                    Text("Profit is an estimate based only on entries you add. Add platform fees, shipping, GST and returns to improve accuracy.")
                        .font(.footnote).foregroundStyle(.secondary)
                        .padding(14).frame(maxWidth: .infinity, alignment: .leading)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                }.padding()
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingAdd = true } label: { Image(systemName: "plus.circle.fill").font(.title2) }
                }
            }
        }
    }
}

struct MetricCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon).font(.headline).foregroundStyle(color)
                .frame(width: 34, height: 34).background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.system(.headline, design: .rounded).weight(.bold)).minimumScaleFactor(0.65).lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading).padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
    }
}

struct EntriesView: View {
    @EnvironmentObject private var store: LedgerStore
    @Binding var showingAdd: Bool
    @State private var filter = "All"
    private var filtered: [LedgerEntry] {
        filter == "All" ? store.entries : store.entries.filter { $0.kind.rawValue == filter }
    }
    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("Filter", selection: $filter) {
                    ForEach(["All", "Sale", "Expense", "Return"], id: \.self) { Text($0).tag($0) }
                }.pickerStyle(.segmented).padding(.horizontal)
                if filtered.isEmpty { EmptyState() }
                else {
                    List {
                        ForEach(filtered) { entry in EntryRow(entry: entry).listRowSeparator(.hidden) }
                            .onDelete { offsets in
                                let ids = offsets.map { filtered[$0].id }
                                store.entries.removeAll { ids.contains($0.id) }
                            }
                    }.listStyle(.plain)
                }
            }
            .navigationTitle("Entries")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showingAdd = true } label: { Image(systemName: "plus") } } }
        }
    }
}

struct EntryRow: View {
    let entry: LedgerEntry
    private var sign: String { entry.kind == .expense || entry.kind == .refund ? "−" : "+" }
    private var color: Color { entry.kind == .sale ? .green : .orange }
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: entry.kind == .sale ? "indianrupeesign.circle" : entry.kind == .refund ? "arrow.uturn.backward.circle" : "creditcard")
                .font(.title2).foregroundStyle(color).frame(width: 42, height: 42)
                .background(color.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.title).font(.subheadline.weight(.semibold))
                Text("\(entry.channel.rawValue) · \(entry.date.formatted(date: .abbreviated, time: .omitted))")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text("\(sign)\(entry.amount.inr)").font(.subheadline.weight(.semibold)).foregroundStyle(color)
        }.padding(.vertical, 5)
    }
}

struct EmptyState: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "tray").font(.system(size: 34)).foregroundStyle(.secondary)
            Text("Nothing here yet").font(.headline)
            Text("Add your first sale or expense to get started.").font(.subheadline).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }.frame(maxWidth: .infinity).padding(34)
    }
}

struct AddEntryView: View {
    @EnvironmentObject private var store: LedgerStore
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var amount = ""
    @State private var kind: EntryKind = .sale
    @State private var channel: SalesChannel = .meesho
    @State private var category: ExpenseCategory = .inventory
    @State private var date = Date()
    @State private var note = ""

    private var validAmount: Double? {
        Double(amount.replacingOccurrences(of: ",", with: "").trimmingCharacters(in: .whitespaces))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Entry details") {
                    Picker("Type", selection: $kind) {
                        ForEach(EntryKind.allCases) { Text($0.rawValue).tag($0) }
                    }
                    TextField("Description", text: $title)
                    TextField("Amount (₹)", text: $amount).keyboardType(.decimalPad)
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    Picker("Platform", selection: $channel) {
                        ForEach(SalesChannel.allCases) { Text($0.rawValue).tag($0) }
                    }
                    if kind == .expense {
                        Picker("Category", selection: $category) {
                            ForEach(ExpenseCategory.allCases) { Text($0.rawValue).tag($0) }
                        }
                    }
                    TextField("Note (optional)", text: $note, axis: .vertical)
                }
                Section {
                    Text(kind == .sale ? "Sale amount adds to revenue." : kind == .refund ? "Return amount is deducted from revenue." : "Expense amount is deducted from estimated profit.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
            .navigationTitle("New entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let value = validAmount, value > 0, !title.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        store.add(LedgerEntry(title: title, amount: value, kind: kind, channel: channel, category: category, date: date, note: note))
                        dismiss()
                    }.disabled((validAmount ?? 0) <= 0 || title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}

struct ReportsView: View {
    @EnvironmentObject private var store: LedgerStore
    var body: some View {
        NavigationStack {
            List {
                Section("Business summary") {
                    ReportLine(title: "Total sales", value: store.totalSales)
                    ReportLine(title: "Returns / refunds", value: store.totalReturns)
                    ReportLine(title: "Net sales", value: store.netRevenue)
                    ReportLine(title: "Expenses", value: store.totalExpenses)
                    ReportLine(title: "Estimated profit", value: store.estimatedProfit, emphasized: true)
                }
                Section("By platform") {
                    ForEach(SalesChannel.allCases) { channel in
                        let sales = store.entries.filter { $0.channel == channel && $0.kind == .sale }.reduce(0) { $0 + $1.amount }
                        let expenses = store.entries.filter { $0.channel == channel && $0.kind != .sale }.reduce(0) { $0 + $1.amount }
                        HStack { Text(channel.rawValue); Spacer(); Text((sales - expenses).inr).foregroundStyle(.secondary) }
                    }
                }
            }.navigationTitle("Reports")
        }
    }
}

struct ReportLine: View {
    let title: String
    let value: Double
    var emphasized = false
    var body: some View {
        HStack {
            Text(title).fontWeight(emphasized ? .bold : .regular)
            Spacer()
            Text(value.inr).fontWeight(emphasized ? .bold : .semibold)
        }
    }
}

struct SettingsView: View {
    @EnvironmentObject private var store: LedgerStore
    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $store.appearance) {
                        ForEach(AppearanceMode.allCases) { Text($0.rawValue).tag($0) }
                    }
                }
                Section("About") {
                    LabeledContent("App", value: "EcomLedger")
                    LabeledContent("Currency", value: "Indian Rupee (₹)")
                    Text("Your entries are stored locally on this device. Keep a separate backup before changing or resetting your phone.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }.navigationTitle("Settings")
        }
    }
}
