# Za2zo2a — Ride‑Hailing Platform 🚗

A full‑stack, production‑style ride‑hailing application built with **Flutter**. Za2zo2a covers the complete trip lifecycle for both **riders** and **drivers** — from booking and live tracking to in‑ride safety, chat, ratings and wallet payments — and connects to a **Node.js/TypeScript backend** and a **Flutter‑web admin panel**.

The app ships **fully bilingual (Arabic 🇪🇬 / English 🇬🇧)** with runtime language switching, light/dark theming, and OpenStreetMap‑based maps.

---

## ✨ Features

### Rider
- **Book a ride** — set pickup & destination by search, map pin, or saved places (Home / Work / custom).
- **Live trip tracking** — real‑time driver location and status over WebSockets.
- **In‑ride chat** — two‑way messaging between rider and driver during an active trip.
- **Ratings & trip history** — rate completed trips and browse full ride history with details.
- **Wallet & payments** — top up a wallet and pay via **Paymob** (mobile wallet / card).
- **Notifications** — real‑time inbox for trip and account events.

### Safety Suite
- **SOS emergency** — hold‑to‑activate button that shares your live location with trusted contacts on WhatsApp.
- **Live location sharing** — a self‑updating public link family can follow until you stop sharing.
- **Emergency contacts** — pick from device contacts or add manually.
- **Voice recording** — securely record and upload ride audio.
- **Quick actions** — one‑tap call to emergency services and safety resources.

### Driver
- **Driver onboarding** — sign‑up with license & vehicle details.
- **Document verification** — uploaded documents stay *pending* until an admin approves them from the panel.
- **Active‑trip screen** — accept, navigate, and complete trips.
- **Profile & preferences** — editable profile with photo (stored on Cloudinary).

### Platform
- **Bilingual (AR/EN)** — 310+ localized strings via Flutter `gen-l10n`, with instant locale switching.
- **Light & dark themes.**
- **Admin panel integration** — a companion Flutter‑web app for managing riders, drivers, trips and document approvals.

---

## 🏗️ Architecture

- **Clean, feature‑first structure** — each feature (`auth`, `home`, `trip`, `safety`, `payment`, `chat`, …) owns its `data / cubit / views` layers.
- **State management** — `flutter_bloc` (Cubit pattern) throughout.
- **Dependency injection** — `get_it` service locator (`injection_container.dart`).
- **Routing** — centralized declarative navigation with `go_router`.
- **Networking** — `dio` client with interceptors and a typed endpoints layer.
- **Real‑time** — `web_socket_channel` for live tracking and chat.
- **Responsive UI** — custom extension‑based scaling so layouts adapt across screen sizes.

```
lib/
├── core/            # constants, network, services, shared widgets, utils
├── features/        # auth, chat, driver, home, map, notifications,
│                    # payment, profile, role_selection, safety, trip, trips, wallet …
├── l10n/            # app_en.arb / app_ar.arb + generated localizations
├── injection_container.dart
└── main.dart
```

---

## 🛠️ Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter · Dart |
| **State** | flutter_bloc (Cubit) |
| **DI** | get_it |
| **Routing** | go_router |
| **Networking** | dio · REST |
| **Realtime** | web_socket_channel |
| **Maps** | flutter_map · OpenStreetMap · OSRM · latlong2 |
| **Location** | geolocator · permission_handler |
| **Media** | image_picker · record · audioplayers · Cloudinary |
| **Auth / Push** | Firebase (Core, Auth) |
| **Payments** | Paymob · in‑app wallet |
| **i18n** | flutter_localizations · intl · gen‑l10n |
| **Backend** | Node.js · Express · TypeScript · MongoDB *(separate repo)* |

---

## 📱 Screenshots

| Login | Home | Live Trip |
|:---:|:---:|:---:|
| <img src="docs/screenshots/01_login.png" width="230"/> | <img src="docs/screenshots/02_home.png" width="230"/> | <img src="docs/screenshots/03_trip_tracking.png" width="230"/> |
| **Notifications** | **Safety Center** _(dark)_ | **Ride History** _(dark)_ |
| <img src="docs/screenshots/04_notifications.png" width="230"/> | <img src="docs/screenshots/05_safety.png" width="230"/> | <img src="docs/screenshots/06_history.png" width="230"/> |

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (stable channel)
- A running instance of the backend API (set its URL in the endpoints/env config)

### Setup
1. **Clone**
   ```bash
   git clone https://github.com/rota259/Za2zo2a.git
   cd Za2zo2a
   ```
2. **Add your API keys** — the real keys file is git‑ignored. Copy the example and fill in your values:
   ```bash
   cp lib/core/constants/api_keys.example.dart lib/core/constants/api_keys.dart
   ```
3. **Install dependencies**
   ```bash
   flutter pub get
   ```
4. **Generate localizations**
   ```bash
   flutter gen-l10n
   ```
5. **Run**
   ```bash
   flutter run
   ```

---

## 🔒 Configuration & Secrets
- `lib/core/constants/api_keys.dart` is **git‑ignored** — no real API keys are committed to the repository.
- Copy `api_keys.example.dart` → `api_keys.dart` and provide your own keys (e.g. TomTom).

---

## 📄 License
Released under the [MIT License](LICENSE).
