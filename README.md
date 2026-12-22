# MoneyMate — Personal Finance & Expense Tracker

![MoneyMate Banner](screenshots/money-mate-banner.jpeg)

[Project Presentation](https://docs.google.com/presentation/d/1cN618HjDeXDfFO-gpvu9j6XmeQ29km6550mN0CZdYRU/edit?usp=sharing)

**MoneyMate** is a bilingual (**English & မြန်မာ / Burmese**) personal finance and expense tracking mobile application built with **Flutter**, **BLoC / Cubit**, and **Firebase**. Designed around **Myanmar Kyat (MMK / ks)** currency support, real-time cloud sync, interactive analytics, and adaptive **System / Light / Dark** theming, MoneyMate helps users effortlessly track and understand their daily cash flow.

---

## ✨ Key Features

- **🌐 Bilingual Localization (English & မြန်မာ / Burmese)**
  - Instant live language switching between **English (`en`)** and **Burmese (`my`)** via `LocaleCubit`, persisted locally with `shared_preferences`.
  - Accessible directly from both the **Login** screen and **Profile Preferences**, automatically translating UI labels, built-in categories, reports, and validation messages while keeping custom user categories intact.

- **🌓 Adaptive System, Light & Dark Themes**
  - Three-mode theme selector (**System Default**, **Light**, and **Dark**) managed by `ThemeCubit` and persisted across app restarts.
  - Custom Material 3 color palettes and theme extensions (`AppThemeExtension`) for crisp contrast across cards, charts, and bottom sheets.

- **🔐 Authentication & User Profiles**
  - Email & Password registration and sign-in powered by **Firebase Authentication**.
  - Reactive route protection using **GoRouter** (`refreshListenable` + `redirect`).
  - Live user profile management (`fullName` editing & membership date) synced with **Cloud Firestore**.

- **💸 Expense & Income Tracking (Full CRUD)**
  - Record, view, edit, and delete **Expense** and **Income** transactions in **MMK (ks)**.
  - Smart category selection that auto-fills localized transaction titles while preserving custom user edits.
  - Date-grouped transaction history with daily net totals, monthly switcher (`< MMM yyyy >`), and `All / Income / Expense` filter tabs.

- **🏷️ Custom Category Management**
  - Preloaded with localized built-in Expense and Income categories.
  - Create, edit, and delete custom categories with a live preview badge, **10 preset colors**, and **20 Material icons**.

- **📊 Interactive Financial Reports**
  - **Monthly** and **Yearly** period views with period-over-period comparison badges.
  - **Total Income**, **Total Expense**, and **Net Savings** cards with automated bilingual **Health Insights**.
  - Interactive **`fl_chart` Donut Chart** with tap-to-inspect segments, floating callout badges, and ranked category progress bars.

- **📡 Offline Awareness & Real-Time Cloud Sync**
  - Live connectivity banner (`connectivity_plus`) with automatic Cloud Firestore offline caching.

---

## 🏗️ Architecture & Tech Stack

MoneyMate follows a clean, layered architecture separating UI widgets, state management, localization, and Firebase services:

| Layer | Technology / Pattern |
| :--- | :--- |
| **Framework** | Flutter (Dart, Material 3) |
| **State Management** | `flutter_bloc` (Cubit) + `equatable` |
| **Dependency Injection** | `get_it` Service Locator |
| **Navigation** | `go_router` (`StatefulShellRoute` + Reactive Auth Guards) |
| **Localization** | `flutter_localizations` + `LocaleCubit` + `AppStrings` (`en` / `my`) |
| **Backend & Database** | Firebase Authentication & Cloud Firestore |
| **Charts & Visualization** | `fl_chart` |
| **Local Storage & Utils** | `shared_preferences`, `intl`, `connectivity_plus`, `shimmer` |
