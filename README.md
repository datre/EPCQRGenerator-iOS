# EPC QR Code Generator

A beautiful, professional iOS app for creating EPC QR codes for SEPA payments. Built with SwiftUI and following the official EPC QR code standard.

## Features

### ✨ Simple Mode
- Quick entry for essential payment information
- IBAN validation with real-time checksum verification
- Clean, intuitive interface
- Recipient name, IBAN, amount, and payment reference fields

### ⚙️ Advanced Mode
- Access to all EPC QR code specification fields
- BIC/SWIFT code support
- Purpose codes (SEPA payment types)
- Structured references (ISO 11649 RF format)
- Additional beneficiary information
- Info buttons explaining each field

### 💾 Draft Management
- Save payment templates for reuse
- Quick access to frequently used payments
- Edit and delete saved drafts
- Swipe actions for easy management

### 📱 QR Code Features
- High-quality QR code generation
- Share QR codes via any app
- Copy EPC string to clipboard
- Display payment details for verification
- Validation before generation

### ✅ Validation
- Real-time IBAN checksum validation
- Country-specific IBAN length verification
- Visual feedback (green checkmark/red X)
- Character limit enforcement
- Error messages before QR generation

## Technical Implementation

### EPC QR Code Standard Compliance
This app follows the official EPC QR code specification:
- Service Tag: BCD
- Version: 002
- Character Set: UTF-8 (1)
- Identification: SCT (SEPA Credit Transfer)
- All field length limits enforced
- Proper line structure in generated codes

### IBAN Validation
- Full mod-97 checksum algorithm
- Support for 60+ countries
- Country-specific length validation
- Proper formatting with spaces

### Architecture
- **SwiftUI**: Modern, declarative UI framework
- **MVVM Pattern**: Clean separation of concerns
- **Observable Objects**: Reactive state management
- **File Persistence**: Local JSON storage for drafts
- **CoreImage**: High-quality QR code generation

## Project Structure

```
EPCQRGenerator/
├── EPCQRGeneratorApp.swift    # App entry point
├── ContentView.swift            # Tab navigation
├── Views/
│   ├── SimplePaymentView.swift     # Main payment form
│   ├── AdvancedPaymentView.swift   # Advanced fields
│   ├── QRCodeView.swift            # QR display & sharing
│   └── DraftsListView.swift        # Saved drafts
├── Models/
│   ├── PaymentDraft.swift          # Payment data model
│   └── DraftManager.swift          # Draft persistence
├── Utilities/
│   ├── EPCQRCodeGenerator.swift    # QR generation logic
│   └── IBANValidator.swift         # IBAN validation
├── Assets.xcassets/
└── Info.plist
```

## Requirements

- iOS 16.0 or later
- Xcode 15.0 or later
- Swift 5.9 or later

## Installation

1. Open `EPCQRGenerator.xcodeproj` in Xcode
2. Select your development team in Signing & Capabilities
3. Build and run on your device or simulator

## Usage

### Creating a Payment QR Code

1. **Simple Mode** (Default)
   - Enter the recipient's IBAN (with automatic validation)
   - Enter the recipient's name
   - Optionally add an amount
   - Add a payment reference if needed
   - Tap "Generate QR Code"

2. **Advanced Mode**
   - Tap "Advanced" for additional fields
   - Set BIC/SWIFT code if required
   - Add SEPA purpose codes
   - Include structured references
   - Add beneficiary information
   - Each field has an info button for explanation

3. **Saving Drafts**
   - Fill in payment details
   - Tap "Save Draft"
   - Give your draft a memorable name
   - Access later from the Drafts tab

### Managing Drafts

- View all saved drafts in the Drafts tab
- Tap a draft to edit it
- Swipe left for quick actions:
  - Generate QR Code
  - Delete draft
- Updated timestamps show when drafts were last modified

### Sharing QR Codes

Once a QR code is generated:
- **Share**: Save to Photos, send via Messages/Email, etc.
- **Copy**: Copy the EPC string to clipboard for manual use
- **Verify**: Review payment details before sharing

## Design Philosophy

### Color Scheme
- **Primary Blue**: #0066CC (Trust & professionalism)
- **Success Green**: #00C853 (Validation feedback)
- **Error Red**: #FF3B30 (iOS standard)
- **Background**: #F9FAFB (Soft, modern gray)

### UI Principles
- Clean, minimal design
- Clear visual hierarchy
- Generous spacing and padding
- Subtle shadows for depth
- Native iOS design patterns
- Intuitive navigation

## Offline Functionality

This app works **completely offline**:
- No internet connection required
- No external API calls
- All processing done locally
- Data stored on device only
- No analytics or tracking

## Privacy & Security

- All data stays on your device
- No cloud sync or external storage
- No analytics or telemetry
- File protection for saved drafts
- No personal data collection

## EPC QR Code Fields

| Field | Max Length | Description |
|-------|-----------|-------------|
| Service Tag | 3 | Always "BCD" |
| Version | 3 | EPC version (002) |
| Character Set | 1 | 1 = UTF-8 |
| Identification | 3 | SCT = SEPA Credit Transfer |
| BIC | 11 | Bank Identifier (optional) |
| Beneficiary Name | 70 | Recipient name |
| Beneficiary IBAN | 34 | Recipient account |
| Amount | 12 | EUR format (EUR123.45) |
| Purpose | 4 | SEPA purpose code |
| Structured Reference | 35 | ISO 11649 RF reference |
| Remittance Info | 140 | Free text reference |
| Beneficiary Info | 70 | Additional information |

## Common SEPA Purpose Codes

- **SALA**: Salary payment
- **PENS**: Pension payment
- **SUPP**: Supplier payment
- **TAXS**: Tax payment
- **GDDS**: Purchase of goods
- **CHAR**: Charity payment

## Troubleshooting

### IBAN Not Validating
- Ensure no spaces at the beginning/end
- Check country code (first 2 letters)
- Verify check digits (characters 3-4)
- Confirm correct length for country

### QR Code Not Scanning
- Ensure good lighting
- Hold phone steady
- Try increasing screen brightness
- Verify banking app supports EPC codes

### App Not Building
- Check iOS deployment target (16.0+)
- Verify Swift version (5.9+)
- Clean build folder (Cmd+Shift+K)
- Reset package caches if needed

## Future Enhancements

Potential features for future versions:
- QR code scanning to import payments
- iCloud sync for drafts
- Export drafts as CSV
- Multiple currency support
- Batch QR code generation
- Payment history
- Widget support
- Dark mode optimization

## Credits

Developed with ❤️ using SwiftUI
Based on the official EPC QR Code specification

## License

This is a sample project created for educational purposes.

## Support

For issues or questions:
1. Check the info buttons in Advanced mode
2. Verify IBAN format and validation
3. Review EPC standard documentation
4. Test with a compatible banking app

---

**Note**: This app generates standard EPC QR codes. Always verify payment details before sharing QR codes. The app does not process payments itself - it only creates QR codes that banking apps can scan.
