# EcomLedger

E-commerce ka seedha hisaab — **kitna kamaya, kitna kharcha hua, net kitna bacha.**

Minimal, clean look, smooth animations, light + dark theme, aur 4 theme rang.
App poori offline chalti hai, data sirf phone me rehta hai.

## App me kya hai

- **Hisaab (Home)** — Net Bacha bada-bada, saath me ring jo dikhati hai kamai ka kitna % kharcha gaya.
  Neeche Kitna Kamaya / Kitna Kharcha, "Kharcha kahan gaya" category-wise, aur haal ki entries.
  Upar Aaj / Is Mahine / Sab ka filter.
- **+ Entry** — Kamaya ya Kharcha chuno, amount likho, category chuno (Sale, Settlement /
  Maal, Courier, Packaging, Return charge, Ads, Platform fee…), chaaho toh note aur tareekh.
- **Entries** — saari entries tareekh-wise, Kamaya/Kharcha filter, tap karke badlo ya delete karo.
- **Settings** — Light / Dark / Auto theme, theme rang, backup (share sheet se Files me save)
  aur backup se restore.

## Formula

```
Net Bacha = Kul Kamaya − Kul Kharcha
```

Example: Kamaya ₹12,500 (Sale ₹10,000 + Settlement ₹2,500),
Kharcha ₹3,000 (Courier ₹1,800 + Packaging ₹700 + Ads ₹500)
→ Net Bacha **₹9,500**, kharcha kamai ka **24%**.

## IPA / APK banana (GitHub Actions)

1. `.github/workflows/build.yml` file repo me honi chahiye (ek baar paste karke commit karo).
2. Push karte hi dono build chalenge — **Actions** tab me dekho.
3. Build pass hone par run page ke neeche **Artifacts** se download karo:
   - `EcomLedger-unsigned-ipa` — iPhone ke liye
   - `EcomLedger-debug-apk` — Android ke liye
4. IPA unsigned hoti hai: **AltStore ya Sideloadly** se apni Apple ID se sign karke iPhone par lagao.
   Free Apple ID par app lagbhag 7 din chalti hai, phir dobara sign karna padta hai.

## Files

- `index.html` — poori app, ek hi file, koi CDN nahi (offline)
- `capacitor.config.json` / `package.json` — Capacitor 7 setup (`com.wemake.ecomledger`)
- `scripts/assemble.py` — `index.html` ko `www/` me copy karta hai
- `scripts/patch-ios.py` / `scripts/patch-android.py` — naam + icon set karte hain
- `resources/icon-1024.png.b64` — app icon (base64 text; build ke time PNG banti hai)

## Data safety

Data phone ke andar hi rehta hai. App delete/reinstall karne se pehle
Settings → **Backup banao** se backup file Files/Downloads me save hui hai ya nahi, check kar lena.
