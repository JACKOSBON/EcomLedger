import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject private var store: LedgerStore
    @AppStorage("appearanceMode") private var appearanceModeRaw = AppearanceMode.system.rawValue
    @AppStorage("accentTheme") private var accentRaw = AccentTheme.green.rawValue

    @State private var backupURL: URL? = nil
    @State private var showImporter = false
    @State private var pendingRestore: [LedgerEntry]? = nil
    @State private var message: String? = nil

    private var accent: AccentTheme { AccentTheme(rawValue: accentRaw) ?? .green }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                lookCard
                dataCard
                aboutCard
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 120)
        }
        .background(Color(.systemGroupedBackground))
        .fileImporter(isPresented: $showImporter,
                      allowedContentTypes: [.json],
                      allowsMultipleSelection: false) { result in
            handleImport(result)
        }
        .alert("Restore karein?",
               isPresented: Binding(get: { pendingRestore != nil },
                                    set: { if !$0 { pendingRestore = nil } })) {
            Button("Restore karo", role: .destructive) {
                if let pendingRestore {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) {
                        store.replaceAll(with: pendingRestore)
                    }
                    message = "Restore ho gaya — \(pendingRestore.count) entries ✓"
                }
                pendingRestore = nil
            }
            Button("Rehne do", role: .cancel) { pendingRestore = nil }
        } message: {
            Text("\(pendingRestore?.count ?? 0) entries restore hongi. Abhi ki \(store.entries.count) entries hat jayengi.")
        }
        .alert("EcomLedger",
               isPresented: Binding(get: { message != nil },
                                    set: { if !$0 { message = nil } })) {
            Button("Theek hai", role: .cancel) { message = nil }
        } message: {
            Text(message ?? "")
        }
        .onAppear { prepareBackup() }
        .onChange(of: store.entries.count) { _, _ in prepareBackup() }
    }

    // MARK: Look

    private var lookCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 16) {
                Text("Look")
                    .font(.system(size: 15, weight: .bold))

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Theme")
                            .font(.system(size: 15, weight: .semibold))
                        Text("Light ya dark, jaise pasand")
                            .font(.system(size: 12.5))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Picker("Theme", selection: $appearanceModeRaw.animation(.easeInOut(duration: 0.3))) {
                        ForEach(AppearanceMode.allCases) { mode in
                            Text(mode.label).tag(mode.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 190)
                }

                Divider()

                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Rang")
                            .font(.system(size: 15, weight: .semibold))
                        Text("App ka main colour")
                            .font(.system(size: 12.5))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    HStack(spacing: 12) {
                        ForEach(AccentTheme.allCases) { theme in
                            Button {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
                                    accentRaw = theme.rawValue
                                }
                            } label: {
                                Circle()
                                    .fill(theme.color)
                                    .frame(width: 36, height: 36)
                                    .overlay(
                                        Circle().stroke(Color.primary,
                                                        lineWidth: accent == theme ? 3 : 0)
                                    )
                                    .scaleEffect(accent == theme ? 1.1 : 1.0)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    // MARK: Data

    private var dataCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                Text("Data")
                    .font(.system(size: 15, weight: .bold))

                HStack {
                    Text("Total entries")
                        .font(.system(size: 15, weight: .semibold))
                    Spacer()
                    Text("\(store.entries.count) · net \(Money.format(store.totals(for: .all).net))")
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }

                if let backupURL {
                    ShareLink(item: backupURL) {
                        wideButtonLabel("Backup banao (share / save)", symbol: "square.and.arrow.up")
                    }
                }

                ShareLink(item: monthSummary) {
                    wideButtonLabel("Is mahine ka hisaab share karo", symbol: "paperplane")
                }

                Button {
                    showImporter = true
                } label: {
                    wideButtonLabel("Backup se restore karo", symbol: "square.and.arrow.down")
                }
                .buttonStyle(.plain)

                Text("Data sirf isi phone me rehta hai, internet nahi chahiye. App delete karne se pehle backup file Files me save hui hai ya nahi, zaroor check kar lena.")
                    .font(.system(size: 12.5))
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
            }
        }
    }

    private func wideButtonLabel(_ title: String, symbol: String) -> some View {
        HStack(spacing: 9) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
            Text(title)
                .font(.system(size: 15, weight: .bold))
        }
        .foregroundStyle(.primary)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 15)
        .background(Color(.tertiarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var monthSummary: String {
        let t = store.totals(for: .month)
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_IN")
        f.dateFormat = "MMMM yyyy"
        var lines = [
            "EcomLedger — \(f.string(from: Date())) ka hisaab",
            "Kamaya: \(Money.format(t.income))",
            "Kharcha: \(Money.format(t.expense))",
            "Net Bacha: \(Money.format(t.net))",
            "Return charge: \(Money.format(store.returnChargeTotal(for: .month)))"
        ]
        for row in store.platformTotals(for: .month) {
            lines.append("\(row.platform): net \(Money.format(row.net))")
        }
        return lines.joined(separator: "\n")
    }

    // MARK: About

    private var aboutCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text("EcomLedger")
                    .font(.system(size: 15, weight: .bold))
                Text("E-commerce ka seedha hisaab — kitna kamaya, kitna kharcha hua, aur net kitna bacha. Roz bas + dabao, amount likho, category chuno, save.")
                    .font(.system(size: 13.5))
                    .foregroundStyle(.secondary)
                    .lineSpacing(4)
            }
        }
    }

    // MARK: Backup / restore

    private func prepareBackup() {
        let backup = BackupFile(entries: store.entries)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(backup) else { return }
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        let name = "ecomledger-backup-\(f.string(from: Date())).json"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        if (try? data.write(to: url)) != nil {
            backupURL = url
        }
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        guard case .success(let urls) = result, let url = urls.first else { return }
        let accessed = url.startAccessingSecurityScopedResource()
        defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url) else {
            message = "Ye backup file padhi nahi gayi."
            return
        }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        if let backup = try? decoder.decode(BackupFile.self, from: data) {
            pendingRestore = backup.entries
        } else if let entries = try? decoder.decode([LedgerEntry].self, from: data) {
            pendingRestore = entries
        } else {
            // Purani HTML app ka backup (date "yyyy-MM-dd" string me hota hai)
            if let entries = decodeLegacyBackup(data) {
                pendingRestore = entries
            } else {
                message = "Ye backup file sahi nahi lagi."
            }
        }
    }

    private struct LegacyEntry: Decodable {
        var id: String?
        var type: String
        var amount: Double
        var cat: String?
        var note: String?
        var date: String
    }

    private struct LegacyBackup: Decodable {
        var entries: [LegacyEntry]
    }

    private func decodeLegacyBackup(_ data: Data) -> [LedgerEntry]? {
        guard let legacy = try? JSONDecoder().decode(LegacyBackup.self, from: data) else {
            return nil
        }
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        f.locale = Locale(identifier: "en_US_POSIX")
        return legacy.entries.compactMap { e in
            guard let day = f.date(from: e.date) else { return nil }
            return LedgerEntry(type: e.type == "in" ? .income : .expense,
                               amount: e.amount,
                               category: e.cat ?? "Other",
                               note: e.note ?? "",
                               date: day)
        }
    }
}
