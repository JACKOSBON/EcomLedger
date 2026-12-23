import SwiftUI
import UIKit

struct EntryFormView: View {
    @EnvironmentObject private var store: LedgerStore
    @Environment(\.dismiss) private var dismiss
    @AppStorage("accentTheme") private var accentRaw = AccentTheme.green.rawValue

    /// nil matlab nayi entry, warna edit.
    let existing: LedgerEntry?

    @State private var type: EntryType
    @State private var amountText: String
    @State private var category: String
    @State private var note: String
    @State private var platform: String
    @State private var date: Date
    @State private var showDeleteConfirm = false
    @FocusState private var amountFocused: Bool

    init(existing: LedgerEntry?) {
        self.existing = existing
        _type = State(initialValue: existing?.type ?? .income)
        _amountText = State(initialValue: existing.map { String(Int($0.amount)) } ?? "")
        _category = State(initialValue: existing?.category ?? EntryType.income.categories[0])
        _note = State(initialValue: existing?.note ?? "")
        _platform = State(initialValue: existing?.platform ?? "")
        _date = State(initialValue: existing?.date ?? Date())
    }

    private var accent: AccentTheme { AccentTheme(rawValue: accentRaw) ?? .green }
    private var typeColor: Color { type == .income ? accent.color : .red }

    private var amount: Double {
        Double(amountText.replacingOccurrences(of: ",", with: "")) ?? 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    typePicker
                    amountField
                    categoryPicker
                    platformPicker
                    noteAndDate
                    saveButton
                    if existing != nil {
                        deleteButton
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 30)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(existing == nil ? "Nayi Entry" : "Entry badlo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Band karo") { dismiss() }
                }
            }
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                    amountFocused = true
                }
            }
            .confirmationDialog("Ye entry delete kar dein?",
                                isPresented: $showDeleteConfirm,
                                titleVisibility: .visible) {
                Button("Delete karo", role: .destructive) {
                    if let existing {
                        store.delete(existing)
                    }
                    dismiss()
                }
                Button("Rehne do", role: .cancel) {}
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: Type

    private var typePicker: some View {
        HStack(spacing: 5) {
            ForEach(EntryType.allCases) { t in
                Button {
                    withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
                        type = t
                        if !t.categories.contains(category) {
                            category = t.categories[0]
                        }
                    }
                } label: {
                    Text(t == .income ? "＋ Kamaya" : "− Kharcha")
                        .font(.system(size: 15, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .foregroundStyle(type == t ? Color.white : Color.secondary)
                        .background(type == t
                                    ? (t == .income ? accent.color : Color.red)
                                    : Color.clear,
                                    in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .background(Color(.tertiarySystemGroupedBackground),
                    in: RoundedRectangle(cornerRadius: 17, style: .continuous))
    }

    // MARK: Amount

    private var amountField: some View {
        HStack(spacing: 6) {
            Text("₹")
                .font(.system(size: 34, weight: .heavy))
                .foregroundStyle(.secondary)
            TextField("0", text: $amountText)
                .font(.system(size: 46, weight: .heavy))
                .monospacedDigit()
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.center)
                .frame(width: 175)
                .focused($amountFocused)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
    }

    // MARK: Category

    private var categoryPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("CATEGORY")
                .font(.system(size: 12, weight: .bold))
                .tracking(1)
                .foregroundStyle(.secondary)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 108), spacing: 9)],
                      alignment: .leading, spacing: 9) {
                ForEach(type.categories, id: \.self) { cat in
                    Chip(title: cat, selected: category == cat, selectedColor: typeColor) {
                        category = cat
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .animation(.spring(response: 0.4, dampingFraction: 0.85), value: type)
    }

    // MARK: Platform

    private var platformPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("PLATFORM (CHAAHO TOH)")
                .font(.system(size: 12, weight: .bold))
                .tracking(1)
                .foregroundStyle(.secondary)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: 9)],
                      alignment: .leading, spacing: 9) {
                ForEach(Platform.all, id: \.self) { name in
                    Chip(title: name, selected: platform == name, selectedColor: accent.color) {
                        platform = (platform == name) ? "" : name
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Note + date

    private var noteAndDate: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                Text("NOTE (CHAAHO TOH)")
                    .font(.system(size: 12, weight: .bold))
                    .tracking(1)
                    .foregroundStyle(.secondary)
                TextField("Jaise: Flipkart settlement, 20 parcel courier…", text: $note)
                    .font(.system(size: 15.5))
                    .padding(15)
                    .background(Color(.secondarySystemGroupedBackground),
                                in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            HStack {
                Text("Tareekh")
                    .font(.system(size: 15, weight: .semibold))
                Spacer()
                DatePicker("", selection: $date, displayedComponents: .date)
                    .labelsHidden()
            }
            .padding(15)
            .background(Color(.secondarySystemGroupedBackground),
                        in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    // MARK: Save / delete

    private var saveButton: some View {
        Button {
            save()
        } label: {
            Text(existing != nil
                 ? "Badlaav save karo"
                 : (type == .income ? "Kamaya add karo" : "Kharcha add karo"))
                .font(.system(size: 16.5, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .background(type == .income ? accent.gradient
                            : LinearGradient(colors: [.red, Color(red: 0.79, green: 0.16, blue: 0.19)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing),
                            in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                .opacity(amount > 0 ? 1 : 0.45)
        }
        .buttonStyle(.plain)
        .disabled(amount <= 0)
        .animation(.easeInOut(duration: 0.25), value: amount > 0)
        .animation(.easeInOut(duration: 0.3), value: type)
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            showDeleteConfirm = true
        } label: {
            Text("Ye entry delete karo")
                .font(.system(size: 15, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
        }
    }

    private func save() {
        guard amount > 0 else { return }
        let rounded = (amount * 100).rounded() / 100
        if var entry = existing {
            entry.type = type
            entry.amount = rounded
            entry.category = category
            entry.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
            entry.date = date
            entry.platform = platform.isEmpty ? nil : platform
            store.update(entry)
        } else {
            store.add(LedgerEntry(type: type,
                                  amount: rounded,
                                  category: category,
                                  note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                                  date: date,
                                  platform: platform.isEmpty ? nil : platform))
        }
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        dismiss()
    }
}
