import SwiftUI

@main
struct EcomLedgerApp: App {
    @StateObject private var store = LedgerStore()
    @AppStorage("appearanceMode") private var appearanceModeRaw = AppearanceMode.system.rawValue
    @AppStorage("accentTheme") private var accentRaw = AccentTheme.green.rawValue

    private var appearanceMode: AppearanceMode {
        AppearanceMode(rawValue: appearanceModeRaw) ?? .system
    }

    private var accent: AccentTheme {
        AccentTheme(rawValue: accentRaw) ?? .green
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(appearanceMode.colorScheme)
                .tint(accent.color)
        }
    }
}
