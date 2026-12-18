# MoneyMate — Personal Finance & Expense Tracker

![MoneyMate Banner](screenshots/money-mate-banner.jpeg)

**MoneyMate** is a modern personal finance and expense tracking mobile application built with **Flutter**, **BLoC / Cubit**, and **Firebase**. Designed with local **Myanmar Kyat (MMK / ks)** currency support, real-time cloud sync, interactive analytics, and full Dark/Light mode theming, MoneyMate helps users effortlessly track daily cash inflows and outflows.

---

## ✨ Key Features

- **🔐 Authentication & User Profiles**
  - Email & Password registration and sign-in powered by **Firebase Authentication**.
  - Automatic session-based route protection using **GoRouter** (`refreshListenable` + `redirect`).
  - Live user profile management (`fullName` editing & membership metadata) stored in **Cloud Firestore**.

- **💸 Expense & Income Tracking (Full CRUD)**
  - Record, view, edit, and delete **Expense** and **Income** transactions in **MMK (ks)**.
  - Smart category selection that auto-fills transaction titles while preserving custom user edits.
  - Date-grouped transaction history with daily net totals, monthly navigation (`< Month Year >`), and `All / Income / Expense` filter tabs.

- **🏷️ Custom Category Management**
  - Preloaded with built-in default Expense and Income categories.
  - Create, update, and delete custom categories with a live preview badge, **10 preset colors**, and **20 Material icons**.

- **📊 Interactive Financial Reports**
  - **Monthly** and **Yearly** period views with period-over-period comparison badges.
  - **Total Income**, **Total Expenses**, and **Net Savings** summary cards with automated **Health Insights**.
  - Interactive **`fl_chart` Donut Chart** with tap-to-inspect segments, floating category badges, and ranked category progress bars.

- **🌓 Adaptive Light & Dark Theme + Offline Awareness**
  - Instant Light/Dark mode switcher persisted locally via **`shared_preferences`**.
  - Real-time network connectivity banner (`connectivity_plus`) with automatic Firestore offline caching.

---

## 🏗️ Architecture & Tech Stack

MoneyMate follows a clean, layered architecture separating UI widgets, state management, and Firebase services:

| Layer | Technology / Pattern |
| :--- | :--- |
| **Framework** | Flutter (Dart, Material 3) |
| **State Management** | `flutter_bloc` (Cubit) + `equatable` |
| **Dependency Injection** | `get_it` Service Locator |
| **Navigation** | `go_router` (`StatefulShellRoute` + Auth Guards) |
| **Backend & Database** | Firebase Authentication & Cloud Firestore |
| **Charts & Visualization** | `fl_chart` |
| **Local Storage & Utils** | `shared_preferences`, `intl`, `connectivity_plus`, `shimmer` |
