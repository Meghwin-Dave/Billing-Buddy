# Invoice Pro - Smart Billing Solution

A premium, global-standard Flutter application for generating professional invoices with dynamic settings, persistent storage, and Indian currency support.

## 🚀 Key Features

- **Global Standard UI/UX**: Modern, animated interface using Material 3, Outfit typography, and `flutter_animate`.
- **Dynamic Configuration**: Fully customizable company profile, banking details, and authorized signatory.
- **Smart Table Management**: 
  - Dynamic column visibility (Enable/Disable columns).
  - Adjustable column weights for perfect layout control.
  - Automated calculations for Taxable Value, CGST (9%), SGST (9%), and Grand Total.
- **Indian Financial Support**:
  - **Currency Formatting**: True Indian locale formatting (e.g., ₹ 1,00,000.00).
  - **Number-to-Words**: Accurate conversion including Lakhs and Crores with "Only" suffix.
- **Persistent Storage**: All settings are safely stored locally using **Hive**.
- **Professional PDF Generation**: High-quality, right-aligned, and layout-accurate PDF exports.

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev)
- **Database**: [Hive](https://pub.dev/packages/hive) for local persistence.
- **PDF Engine**: [pdf](https://pub.dev/packages/pdf) & [printing](https://pub.dev/packages/printing).
- **Typography**: [Google Fonts (Outfit)](https://fonts.google.com/specimen/Outfit).
- **Animations**: [flutter_animate](https://pub.dev/packages/flutter_animate).
- **Utilities**: [intl](https://pub.dev/packages/intl) for localization.

## 🏁 Getting Started

### Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK

### Installation

1. Clone the repository:
   ```bash
   git clone <repository_url>
   ```

2. Fetch dependencies:
   ```bash
   flutter pub get
   ```

3. Generate Hive adapters:
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

4. Run the app:
   ```bash
   flutter run
   ```

## ⚙️ Configuration

1. Launch the app and tap the **Settings** icon.
2. Fill in your **Company Profile** and **Settlement Details**.
3. Use the **Invoice Customization** section to toggle table columns and adjust their widths.
4. Save settings and start generating professional invoices!

---
Developed with ❤️ for professional billing.
