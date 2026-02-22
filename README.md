# EPC QR Code Generator — iOS

A native iOS app for creating, sharing, and importing EPC/SEPA Credit Transfer QR codes.
Built with SwiftUI, it follows the official [EPC QR Code specification](https://www.europeanpaymentscouncil.eu/document-library/guidance-documents/quick-response-code-guidelines-enable-data-capture-initiation) and works fully offline.

---

## Features

### Create Payment QR Codes
- Enter recipient IBAN, name, optional amount and payment reference
- Real-time IBAN checksum validation with visual feedback (green ✓ / red ✗)
- Advanced fields: BIC/SWIFT, SEPA purpose code, structured reference (ISO 11649 RF), unstructured remittance, beneficiary information

### Import QR Code from Image
- Pick any image from your photo library that contains an EPC QR code
- The app decodes it using Apple's Vision framework and fills the form automatically
- Clear error messages if no QR code is found or it is not a valid EPC code

### Share High-Quality QR Images
- Generated QR codes are embedded in a branded card (header, payment details, footer)
- Card text is fully translated to the user's system language (26 languages supported)
- Share via AirDrop, Messages, Mail, etc. or save to Photos

### Draft Management
- Save payment details as named drafts for quick reuse
- Organize drafts into folders
- Search across all drafts by name, recipient, IBAN, or reference
- Edit, move, and delete drafts with swipe actions
- Each draft gets a unique identity — saving multiple drafts in one session works correctly

### Localization
- 26 languages: English, German, French, Spanish, Italian, Dutch, Portuguese, Polish, Czech, Slovak, Hungarian, Romanian, Bulgarian, Croatian, Slovenian, Estonian, Latvian, Lithuanian, Danish, Swedish, Finnish, Greek, Irish, Maltese, Indonesian, Korean

---

## Requirements

| | Minimum |
|---|---|
| iOS | 16.0 |
| Xcode | 15.0 |
| Swift | 5.9 |

iOS 16 is required for `ImageRenderer` (the composited share image). The QR decoder and photo picker work on iOS 14+.

---

## Building the App

### 1. Clone or download the repository

```bash
git clone <repo-url>
cd EPC_Apps/EPCQRGenerator-iOS
```

### 2. Open in Xcode

```bash
open EPCQRGenerator.xcodeproj
```

Or double-click `EPCQRGenerator.xcodeproj` in Finder.

### 3. Configure signing

1. Select the **EPCQRGenerator** target in the Project navigator
2. Open the **Signing & Capabilities** tab
3. Choose your Apple Developer team from the *Team* drop-down
4. Xcode will automatically manage provisioning profiles

> For running on the simulator no signing configuration is needed.

### 4. Select a run destination

- **Simulator**: pick any iPhone model running iOS 16 or later from the scheme toolbar
- **Physical device**: connect your iPhone, trust the Mac, and select it from the toolbar

### 5. Build and run

Press **⌘R** (or **Product › Run**).

### Troubleshooting

| Problem | Solution |
|---|---|
| Build fails after pulling changes | **Product › Clean Build Folder** (⇧⌘K), then build again |
| Signing error | Verify your Apple Developer account in Xcode Preferences › Accounts |
| Simulator does not show iOS 16 | Download the runtime via **Xcode › Settings › Platforms** |

---

## Project Structure

```
EPCQRGenerator-iOS/
├── EPCQRGenerator.xcodeproj/
├── EPCQRGenerator/
│   ├── EPCQRGeneratorApp.swift      # App entry point & DraftManager injection
│   ├── ContentView.swift            # Tab bar (Create / Drafts)
│   ├── Views/
│   │   ├── SimplePaymentView.swift  # Main form + import-from-image
│   │   ├── AdvancedPaymentView.swift# Optional EPC fields
│   │   ├── QRCodeView.swift         # QR display, share card, copy EPC string
│   │   └── DraftsListView.swift     # Draft list, folders, edit, move
│   ├── Models/
│   │   ├── PaymentDraft.swift       # Codable data model
│   │   └── DraftManager.swift       # CRUD + JSON persistence
│   └── Utilities/
│       ├── EPCQRCodeGenerator.swift # QR generation, decoding, EPC parsing
│       └── IBANValidator.swift      # Mod-97 IBAN checksum + formatting
├── en.lproj/Localizable.strings     # English strings (reference)
├── de.lproj/Localizable.strings     # German
├── …                                # 24 further language bundles
└── README.md
```

### Key frameworks used

| Framework | Purpose |
|---|---|
| SwiftUI | Declarative UI |
| CoreImage | QR code generation (`CIQRCodeGenerator`) |
| Vision | QR code decoding from images (`VNDetectBarcodesRequest`) |
| PhotosUI | System photo picker (`PHPickerViewController`) |
| Foundation | JSON persistence for drafts |

No third-party dependencies — everything uses Apple system frameworks.

---

## EPC QR Code Fields

| # | Field | Max length | Notes |
|---|---|---|---|
| 1 | Service Tag | 3 | Always `BCD` |
| 2 | Version | 3 | Always `002` |
| 3 | Character Set | 1 | `1` = UTF-8 |
| 4 | Identification | 3 | `SCT` = SEPA Credit Transfer |
| 5 | BIC | 11 | Optional |
| 6 | Beneficiary Name | 70 | Required |
| 7 | Beneficiary IBAN | 34 | Required |
| 8 | Amount | 12 | `EUR` prefix, e.g. `EUR12.34`; optional |
| 9 | Purpose Code | 4 | SEPA purpose code; optional |
| 10 | Structured Reference | 35 | ISO 11649 RF reference; optional |
| 11 | Unstructured Remittance | 140 | Free text; optional |
| 12 | Beneficiary Information | 70 | Originator info; optional |

---

## Adding New Translations

A helper script syncs new string keys from the Android project to all iOS language files:

```bash
# Run from the EPC_Apps/ root directory
python3 sync_translations.py
```

The script:
- Reads all `EPCQRGenerator-Android/app/src/main/res/values-*/strings.xml` files
- Converts Android key names (underscores) to iOS key names (dots)
- Converts Android format specifiers (`%s` → `%@`, `%1$d` → `%d`)
- Appends missing keys to every `*.lproj/Localizable.strings` — existing keys are never overwritten

---

## Privacy

- No network access — the app works fully offline
- No analytics, telemetry, or crash reporting
- Payment data is stored only on the device in the app's Documents directory
- The Documents directory is protected with iOS Data Protection (`completeFileProtection`)

---

## License

This project is licensed under the **GNU General Public License v3.0**.
See [LICENSE](LICENSE) for the full text.
