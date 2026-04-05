# 💠 NEXUS TRACK

> A personal expense tracking app built with Flutter — dark, futuristic, and data-forward.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=flat&logo=dart)
![License](https://img.shields.io/badge/license-MIT-teal)

---

## 📱 Overview

Nexus Track is a Flutter-based personal finance app with a **dark sci-fi aesthetic**. It lets you track transactions, set budgets, manage subscriptions, log shared expenses, and store payment methods — all stored in-memory with no backend or database required.

---

## ✨ Features

| Tab | Description |
|-----|-------------|
| 💳 **Transactions** | Log income and expenses with category tagging. Swipe to delete. |
| 📊 **Budget** | Create category budgets with visual progress bars. Edit or dismiss to delete. |
| 🔁 **Subscriptions** | Track recurring services (Monthly / Quarterly / Yearly). |
| 👥 **Shared Expenses** | Record split costs with friends by category. |
| 💳 **Payment Methods** | Save card details with a live animated card preview. |

---

## 🎨 Design Language

- **Theme:** Dark mode — deep navy (`#0F0F1A`, `#1A1A2E`)
- **Accent:** Teal (`Colors.tealAccent`) and Cyan
- **Fonts:** `Orbitron` (headings/labels) · `Exo 2` (body)
- **UI Style:** Glassmorphism — frosted backdrop blur dialogs, gradient cards, neon glow shadows
- **Navigation:** Scrollable `TabBar` inside an `AppBar` with backdrop blur
- **Animations:** `AnimationController` driven fade, scale, and slide transitions on every screen

---

## 🗂️ Project Structure

```
lib/
├── main.dart                  # App entry point → directly opens DashboardPage
├── dashboard_page.dart        # Root scaffold with TabBar & AppBar
├── transaction_tab.dart       # Transactions list + add dialog
├── budget_tab.dart            # Budget cards + progress indicators
├── subscription_tab.dart      # Subscription list + add dialog
├── shared_expense_tab.dart    # Shared expense list + add dialog
└── payment_method_tab.dart    # Payment cards with live preview
```

> All model classes (`Transaction`, `Budget`, `Subscription`, `SharedExpense`, `PaymentMethod`) are defined inline within their respective tab files.

---

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  google_fonts: ^6.2.1           # Orbitron, Exo2 fonts
  font_awesome_flutter: ^10.7.0  # Icon set
  percent_indicator: ^4.2.3      # Budget progress bars
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK `>=3.0.0`
- Dart SDK `>=3.0.0`

### Run

```bash
git clone https://github.com/your-username/nexus-track.git
cd nexus-track
flutter pub get
flutter run
```

---

## 💾 Data Storage

> **All data is in-memory only.**

Data lives in `List<>` variables inside each tab's `StatefulWidget`. Nothing is written to disk, a database, or shared preferences. This means all data resets when the app is closed — intentional for simplicity.

---

## 🔐 Authentication

There is **no login or signup** in this version. The app launches directly into the dashboard.

> Previous versions used `flutter_secure_storage` and a MongoDB Atlas backend via `mongo_dart`. These were removed in favour of a simpler, dependency-free approach.

---

## 🧩 Key Implementation Notes

- **Dialogs** are used for all add/edit flows, built with `BackdropFilter` + `ImageFilter.blur` for the frosted glass effect
- **Dismissible** widgets handle swipe-to-delete on all list items
- **`StatefulBuilder`** is used inside dialogs so dropdown/toggle state updates without closing
- **No `async`** storage calls — all operations are synchronous in-memory updates via `setState()`

---

## 🪪 License

MIT © 2025 Nexus Track