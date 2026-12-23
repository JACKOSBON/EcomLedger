import Foundation
import SwiftUI

// MARK: - Entry type

enum EntryType: String, Codable, CaseIterable, Identifiable {
    case income
    case expense

    var id: String { rawValue }

    var label: String {
        switch self {
        case .income: return "Kamaya"
        case .expense: return "Kharcha"
        }
    }

    var categories: [String] {
        switch self {
        case .income:
            return ["Sale", "Settlement", "Other"]
        case .expense:
            return ["Maal / Product", "Courier", "Packaging", "Return charge", "Ads", "Platform fee", "Other"]
        }
    }
}

// MARK: - Entry

struct LedgerEntry: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var type: EntryType
    var amount: Double
    var category: String
    var note: String
    var date: Date
    var createdAt: Date = Date()
    /// Flipkart / Meesho / Amazon / Offline — purani entries me nahi hota, isliye optional.
    var platform: String? = nil

    var platformName: String { platform ?? "" }
}

enum Platform {
    static let all = ["Flipkart", "Meesho", "Amazon", "Offline", "Other"]
}

// MARK: - Period

enum Period: String, CaseIterable, Identifiable {
    case today
    case week
    case month
    case all

    var id: String { rawValue }

    var label: String {
        switch self {
        case .today: return "Aaj"
        case .week: return "Week"
        case .month: return "Mahina"
        case .all: return "Sab"
        }
    }

    func contains(_ date: Date) -> Bool {
        let cal = Calendar.current
        switch self {
        case .today:
            return cal.isDateInToday(date)
        case .week:
            return cal.isDate(date, equalTo: Date(), toGranularity: .weekOfYear)
        case .month:
            return cal.isDate(date, equalTo: Date(), toGranularity: .month)
        case .all:
            return true
        }
    }
}

// MARK: - Totals

struct Totals {
    var income: Double = 0
    var expense: Double = 0
    var incomeCount: Int = 0
    var expenseCount: Int = 0

    var net: Double { income - expense }

    /// Kharcha, kamai ka kitna percent hai (ring ke liye).
    var expensePercent: Int {
        if income > 0 { return Int((expense / income * 100).rounded()) }
        return expense > 0 ? 100 : 0
    }
}

// MARK: - Store

final class LedgerStore: ObservableObject {
    @Published var entries: [LedgerEntry] = [] {
        didSet { persist() }
    }

    private let key = "ecomledger.entries.v1"
    private var isLoading = false

    init() {
        isLoading = true
        if let data = UserDefaults.standard.data(forKey: key),
           let decoded = try? JSONDecoder().decode([LedgerEntry].self, from: data) {
            entries = decoded
        }
        isLoading = false
    }

    private func persist() {
        guard !isLoading else { return }
        if let data = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    var sorted: [LedgerEntry] {
        entries.sorted {
            if $0.date != $1.date { return $0.date > $1.date }
            return $0.createdAt > $1.createdAt
        }
    }

    func totals(for period: Period) -> Totals {
        var t = Totals()
        for e in entries where period.contains(e.date) {
            switch e.type {
            case .income:
                t.income += e.amount
                t.incomeCount += 1
            case .expense:
                t.expense += e.amount
                t.expenseCount += 1
            }
        }
        return t
    }

    /// Category-wise kharcha, bade se chhota.
    func expenseByCategory(for period: Period) -> [(category: String, amount: Double)] {
        var map: [String: Double] = [:]
        for e in entries where e.type == .expense && period.contains(e.date) {
            map[e.category, default: 0] += e.amount
        }
        return map
            .map { (category: $0.key, amount: $0.value) }
            .sorted { $0.amount > $1.amount }
    }

    /// Return charge category ka kul kharcha (seller ke liye khaas number).
    func returnChargeTotal(for period: Period) -> Double {
        entries
            .filter { $0.type == .expense && $0.category == "Return charge" && period.contains($0.date) }
            .reduce(0) { $0 + $1.amount }
    }

    /// Platform-wise kamaya / kharcha / net, net ke hisaab se bade se chhota.
    func platformTotals(for period: Period)
        -> [(platform: String, income: Double, expense: Double, net: Double)] {
        var map: [String: (income: Double, expense: Double)] = [:]
        for e in entries where period.contains(e.date) && !e.platformName.isEmpty {
            var v = map[e.platformName] ?? (0, 0)
            if e.type == .income { v.income += e.amount } else { v.expense += e.amount }
            map[e.platformName] = v
        }
        return map
            .map { (platform: $0.key, income: $0.value.income,
                    expense: $0.value.expense, net: $0.value.income - $0.value.expense) }
            .sorted { $0.net > $1.net }
    }

    func add(_ entry: LedgerEntry) {
        entries.append(entry)
    }

    func update(_ entry: LedgerEntry) {
        if let i = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[i] = entry
        }
    }

    func delete(_ entry: LedgerEntry) {
        entries.removeAll { $0.id == entry.id }
    }

    func replaceAll(with newEntries: [LedgerEntry]) {
        entries = newEntries
    }
}

// MARK: - Backup file

struct BackupFile: Codable {
    var app: String = "EcomLedger"
    var version: Int = 1
    var exportedAt: Date = Date()
    var entries: [LedgerEntry]
}

// MARK: - Theme

enum AccentTheme: String, CaseIterable, Identifiable {
    case green
    case violet
    case blue
    case orange

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .green: return Color(red: 0.055, green: 0.624, blue: 0.431)
        case .violet: return Color(red: 0.486, green: 0.361, blue: 1.0)
        case .blue: return Color(red: 0.122, green: 0.478, blue: 0.878)
        case .orange: return Color(red: 0.941, green: 0.471, blue: 0.094)
        }
    }

    var deepColor: Color {
        switch self {
        case .green: return Color(red: 0.043, green: 0.478, blue: 0.333)
        case .violet: return Color(red: 0.357, green: 0.239, blue: 0.941)
        case .blue: return Color(red: 0.082, green: 0.373, blue: 0.706)
        case .orange: return Color(red: 0.784, green: 0.369, blue: 0.031)
        }
    }

    var gradient: LinearGradient {
        LinearGradient(colors: [color, deepColor], startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: return "Auto"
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

// MARK: - Formatting

enum Money {
    static func format(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "en_IN")
        formatter.currencyCode = "INR"
        formatter.maximumFractionDigits = 0
        formatter.minimumFractionDigits = 0
        let rounded = (value * 100).rounded() / 100
        if let s = formatter.string(from: NSNumber(value: rounded)) {
            return s
        }
        return "₹\(Int(rounded))"
    }
}

enum DayLabel {
    static func string(for date: Date) -> String {
        if Calendar.current.isDateInToday(date) { return "Aaj" }
        if Calendar.current.isDateInYesterday(date) { return "Kal" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_IN")
        f.dateFormat = "d MMM, EEE"
        return f.string(from: date)
    }
}
