import SwiftUI
import UIKit

enum AppTab: String, CaseIterable {
    case home
    case entries
    case settings

    var label: String {
        switch self {
        case .home: return "Hisaab"
        case .entries: return "Entries"
        case .settings: return "Settings"
        }
    }

    var symbol: String {
        switch self {
        case .home: return "house.fill"
        case .entries: return "list.bullet"
        case .settings: return "gearshape.fill"
        }
    }
}

struct ContentView: View {
    @AppStorage("accentTheme") private var accentRaw = AccentTheme.green.rawValue

    @State private var tab: AppTab = .home
    @State private var showAdd = false
    @State private var editingEntry: LedgerEntry? = nil

    private var accent: AccentTheme { AccentTheme(rawValue: accentRaw) ?? .green }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch tab {
                case .home:
                    HomeView { entry in editingEntry = entry }
                case .entries:
                    EntriesView { entry in editingEntry = entry }
                case .settings:
                    SettingsView()
                }
            }
            .transition(.opacity.combined(with: .move(edge: .bottom)))

            glassBar
                .padding(.horizontal, 18)
                .padding(.bottom, 10)
        }
        .sheet(isPresented: $showAdd) {
            EntryFormView(existing: nil)
        }
        .sheet(item: $editingEntry) { entry in
            EntryFormView(existing: entry)
        }
    }

    // MARK: Glass bottom bar

    private var glassBar: some View {
        HStack(alignment: .center) {
            tabButton(.home)
            tabButton(.entries)

            Button {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                showAdd = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 58, height: 58)
                    .background(accent.gradient, in: Circle())
                    .shadow(color: accent.color.opacity(0.45), radius: 14, x: 0, y: 8)
            }
            .buttonStyle(.plain)
            .offset(y: -14)

            tabButton(.settings)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(
            Capsule().stroke(Color.white.opacity(0.35), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.16), radius: 24, x: 0, y: 12)
    }

    private func tabButton(_ target: AppTab) -> some View {
        let selected = tab == target
        return Button {
            withAnimation(.spring(response: 0.42, dampingFraction: 0.82)) {
                tab = target
            }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        } label: {
            VStack(spacing: 3) {
                Image(systemName: target.symbol)
                    .font(.system(size: 20, weight: .semibold))
                Text(target.label)
                    .font(.system(size: 11, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(selected ? accent.color : Color.secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(selected ? accent.color.opacity(0.13) : Color.clear,
                        in: Capsule())
            .scaleEffect(selected ? 1.05 : 1.0)
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }
}
