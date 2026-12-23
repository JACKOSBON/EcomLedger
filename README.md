# EcomLedger (Native Swift)

E-commerce ka seedha hisaab — **kitna kamaya, kitna kharcha hua, net kitna bacha.**

Proper native iOS app, **Swift + SwiftUI** me bani hui. Koi HTML/WebView nahi.
Minimal clean look, smooth spring animations, light + dark theme, 4 theme rang,
iPhone-style glass bottom bar. Data phone me hi rehta hai (UserDefaults), internet nahi chahiye.

## App me kya hai

- **Hisaab** — Net Bacha bada-bada, ring jo dikhati hai kamai ka kitna % kharcha gaya,
  Kitna Kamaya / Kitna Kharcha cards, Aaj / Is Mahine / Sab filter,
  "Kharcha kahan gaya" category-wise, haal ki entries.
- **+ Entry** — Kamaya ya Kharcha, amount, category chips
  (Sale, Settlement / Maal, Courier, Packaging, Return charge, Ads, Platform fee),
  note aur tareekh. Haptic feedback ke saath save.
- **Entries** — tareekh-wise list, Kamaya/Kharcha filter, swipe karke delete, tap karke edit.
- **Settings** — Auto/Light/Dark theme, theme rang, backup share-sheet se,
  backup se restore (purani HTML app ka backup bhi restore ho jata hai).

## Formula

```
Net Bacha = Kul Kamaya − Kul Kharcha
```

Example: Kamaya ₹12,500, Kharcha ₹3,000 → Net **₹9,500**, kharcha kamai ka **24%**.

## IPA banana (GitHub Actions)

1. `.github/workflows/main.yml` repo me honi chahiye.
2. Push karte hi build chalegi — **Actions** tab me dekho.
3. Pass hone par run page ke neeche **Artifacts** se `EcomLedger-unsigned-ipa` download karo.
4. IPA unsigned hoti hai: **AltStore ya Sideloadly** se apni Apple ID se sign karke iPhone par lagao.
   Free Apple ID par lagbhag 7 din chalti hai, phir dobara sign karna padta hai.

## Xcode me kholna

`EcomLedger.xcodeproj` kholo, scheme **EcomLedger**, iOS 17+ simulator ya iPhone chuno, Run dabao.
Bundle ID: `com.wemake.ecomledger`.

## Files

- `EcomLedger/EcomLedgerApp.swift` — app entry, theme apply
- `EcomLedger/Models.swift` — entry model, store, totals, theme, formatting
- `EcomLedger/ContentView.swift` — glass bottom bar + tabs
- `EcomLedger/HomeView.swift` — hisaab dashboard
- `EcomLedger/EntriesView.swift` — entries list
- `EcomLedger/EntryFormView.swift` — add/edit sheet
- `EcomLedger/SettingsView.swift` — theme, rang, backup/restore
- `EcomLedger/Components.swift` — card, entry row, chip, ring
- `resources/icon-1024.png.b64` — app icon (base64; build ke time PNG banti hai)
