# TxSolveLauncher (iOS)

A lightweight iOS SwiftUI WebView launcher with two buttons:
1. **StockRoI** -> `https://www.txsolve.com/stockroi99`
2. **DeepPocket** -> `https://www.txsolve.com/testdp`

## How to Build the `.ipa` via GitHub Actions (No Mac Required)

1. Create a new repository on GitHub (public or private).
2. Upload all files from this ZIP to the root of the repository (make sure `.github/workflows/build-ipa.yml` is included).
3. Go to the **Actions** tab in your GitHub repository.
4. Click on **Build Unsigned iOS IPA** (it starts automatically on push, or click **Run workflow**).
5. Once the workflow finishes (~2–3 minutes), scroll down to **Artifacts** and download **TxSolveLauncher-IPA**.
6. Extract the downloaded artifact zip to get `TxSolveLauncher.ipa`.
7. Open **Sideloadly**, connect your iPhone (iPhone 14 through iPhone 17), drag `TxSolveLauncher.ipa` into Sideloadly, enter your Apple ID, and click **Start**.
