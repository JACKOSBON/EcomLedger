# EcomLedger

A native SwiftUI starter app for tracking ecommerce sales, returns, expenses and estimated profit.

## Included
- Dashboard with sales, expenses, returns and estimated profit
- Entries for Meesho, Amazon, Flipkart and other channels
- Expense categories: inventory, packaging, shipping, platform fees, advertising, GST and other
- Reports summary by platform
- System, light and dark appearance
- Local on-device persistence using UserDefaults

## Open in Xcode
1. Create a new iOS App project named **EcomLedger** in Xcode (SwiftUI interface, Swift language).
2. Replace the generated app entry file with `EcomLedger/EcomLedgerApp.swift`.
3. Add `EcomLedger/LedgerModels.swift` and `EcomLedger/RootView.swift` to the app target.
4. Set the deployment target to iOS 17 or later.
5. Build and run on an iPhone simulator or connected iPhone.

## Important
Profit is currently an estimate based on the entries entered manually. It does not yet import marketplace orders, calculate marketplace-specific fee slabs, reconcile GST returns, or sync across devices. Validate tax and platform settlement figures against your seller dashboards and accountant records.
