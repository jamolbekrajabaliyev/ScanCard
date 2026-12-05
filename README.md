# ScanCard

Quickly scan, validate, and save bank cards on iOS using camera-based scanning — no manual typing required.

![Swift](https://img.shields.io/badge/Swift-F05138?style=flat-square&logo=swift&logoColor=white)
![UIKit](https://img.shields.io/badge/UIKit-1572B6?style=flat-square)
![Platform](https://img.shields.io/badge/Platform-iOS-black?style=flat-square&logo=apple&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)

---

## Features

- **Card PAN Extraction & Validation:** Extracts 12–19 digit card numbers and validates them with the Luhn algorithm (`CardPANExtractor`).
- **Bank & Processor Detection:** Uses a fast `PrefixTrie` lookup (`UCardDetector` + `UData.bankPrefixes`) to identify local Uzbek banks and card processors (`UBank`, `UCardProc`).
- **Formatted Card Display:** Clean masked/grouped formatting (`CardLabelFormatter`) and interactive gradient card preview (`CAGradientLayer`) with one-tap copy (`UIPasteboard`).
- **Scan History:** Persists scanned cards locally via `ScanHistoryStore` and displays formatted timestamps (`HistoryViewController`).

## Project Structure

```text
ScanCard/
├── AppDelegate.swift
├── SceneDelegate.swift
├── ViewController.swift
├── UCardDetect/
│   ├── PrefixTrie.swift
│   ├── UBank.swift
│   ├── UCardDetectionResult.swift
│   ├── UCardDetector.swift
│   ├── UCardProc.swift
│   └── UData.swift
└── UCardScan/
    ├── CardLabelFormatter.swift
    ├── CardPANExtractor.swift
    ├── CardScanType.swift
    ├── HistoryViewController.swift
    └── StoredCard.swift
```

## Tech Stack

- **Language:** Swift
- **UI:** UIKit (`UITableView`, `UISegmentedControl`, `CAGradientLayer`, `UIPasteboard`)
- **Frameworks:** `Foundation`, `UIKit`, `Vision`, `AVFoundation`
- **Data Structures:** Prefix Trie (`PrefixTrie`) for O(k) BIN/prefix lookup

## Getting Started

1. Clone the repository:
   ```bash
   git clone https://github.com/jamolbekrajabaliyev/ScanCard.git
   cd ScanCard
   ```
2. Open `ScanCard.xcodeproj` in Xcode.
3. Select a physical iOS device (camera access is required for live scanning) and configure your Signing Team.
4. Build and run (`Cmd + R`).

## Screenshots

> Tip: Add 2–3 simulator/device screenshots in a `Screenshots/` folder and embed them here so reviewers can preview the UI immediately.

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.
