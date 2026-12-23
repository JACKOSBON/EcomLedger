import Foundation
import SwiftUI

enum SalesChannel: String, CaseIterable, Codable, Identifiable {
    case meesho = "Meesho"
    case amazon = "Amazon"
    case flipkart = "Flipkart"
    case other = "Other"
    var id: String { rawValue }
}

enum EntryKind: String, CaseIterable, Codable, Identifiable {
    case sale = "Sale"
    case expense = "Expense"
    case refund = "Return"
    var id: String { rawValue }
}

enum ExpenseCategory: String, CaseIterable, Codable, Identifiable {
    case inventory = "Inventory"
    case packaging = "Packaging"
    case shipping = "Shipping"
    case platformFee = "Platform fees"
    case advertising = "Advertising"
    case gst = "GST"
    case other = "Other"
    var id: String { rawValue }
}

struct LedgerEntry: Identifiable, Codable {
    var id = UUID()
    var title: String
    var amount: Double
    var kind: EntryKind
    var channel: SalesChannel
    var category: ExpenseCategory
    var date: Date
    var note: String
}

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"
    var id: String { rawValue }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

@MainActor
final class LedgerStore: ObservableObject {
    @Published var entries: [LedgerEntry] = [] { didSet { save() } }
    @Published var appearance: AppearanceMode = .system {
        didSet { UserDefaults.standard.set(appearance.rawValue, forKey: "appearance") }
    }

    private let storageKey = "ecomledger.entries.v1"

    init() {
        if let raw = UserDefaults.standard.string(forKey: "appearance"),
           let mode = AppearanceMode(rawValue: raw) { appearance = mode }
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let saved = try? JSONDecoder().decode([LedgerEntry].self, from: data) {
            entries = saved
        }
    }

    var totalSales: Double { entries.filter { $0.kind == .sale }.reduce(0) { $0 + $1.amount } }
    var totalExpenses: Double { entries.filter { $0.kind == .expense }.reduce(0) { $0 + $1.amount } }
    var totalReturns: Double { entries.filter { $0.kind == .refund }.reduce(0) { $0 + $1.amount } }
    var netRevenue: Double { totalSales - totalReturns }
    var estimatedProfit: Double { netRevenue - totalExpenses }

    func add(_ entry: LedgerEntry) { entries.insert(entry, at: 0) }
    func delete(at offsets: IndexSet) { entries.remove(atOffsets: offsets) }

    private func save() {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        UserDefaults.standard.set(data, forKey: storageKey)
    }
}

extension Double {
    var inr: String {
        formatted(.currency(code: "INR").locale(Locale(identifier: "en_IN")))
    }
}
