# QuickSlot 🏟️

A premium sports venue and slot booking app built with **Flutter (Feature-first Clean Architecture, Riverpod)** and a custom **Node.js Express backend with PostgreSQL**.

This project was built to demonstrate a scalable, concurrency-safe booking architecture where double-booking is impossible at the database level.

---

## 🚀 Live Cloud Backend
The backend is already fully deployed and seeded! You do not need to run the Node.js server locally to test the mobile app.
- **API Server:** Hosted on Render (`https://swadesai-hackathon-app.onrender.com`)
- **Database:** Hosted on Supabase (PostgreSQL with Connection Pooling enabled)

---

## 📱 Running the Mobile App

Since the app is pre-configured to point to the live cloud backend, running the app is completely frictionless.

1. Ensure the Flutter SDK is installed and `flutter doctor` is clean.
2. Clone the repository and navigate into the project root.
3. Fetch dependencies:
   ```bash
   flutter pub get
   ```
4. Run the app on your preferred device (Windows, Chrome, Android, or iOS):
   ```bash
   flutter run
   ```

*(Note: If you wish to run the backend locally instead, navigate to `/server`, create a `.env` with a `DATABASE_URL`, run `npm install`, then `npm start`, and update `api_endpoints.dart` to point to localhost).*

---

## 🏗️ Architecture & Technical Highlights

This project strictly follows modern, scalable best practices:

- **Backend:** Uses raw SQL with `pg` to guarantee absolute concurrency safety (no double-booking). A Postgres `UNIQUE(slot_id)` constraint combined with a transaction and `SELECT * FROM slots FOR UPDATE` lock ensures perfect atomicity.
- **Frontend:** State is managed purely via **Riverpod 3.x** (`FutureProvider` and `NotifierProvider`). The codebase is divided into a **Feature-first Clean Architecture** separating the `data` layer (models, DTOs, repositories) and the `presentation` layer (UI, controllers).
- **Models:** Built with `Freezed` for immutability and robust JSON serialization.

---

## ✂️ Scope Decisions (What was cut & why)
- **Full Authentication:** Cut in favor of a light `X-User-Id` header (via a dropdown in the app's top bar) to focus entirely on the core booking experience and backend concurrency rules, as permitted by the hackathon instructions.
- **Complex Micro-Animations:** Focused on premium structural styling (colors, glassmorphic layout) and core state handling rather than complex animations due to time constraints.

---

## 🔮 With One More Day
- **Real-time Sync:** Implement Websockets for real-time slot status updates across all connected devices (so slots turn red for everyone instantly without refreshing).
- **Offline Mode:** Implement a local SQLite offline cache for "My Bookings" using `sqflite`.
- **Testing:** Add comprehensive Unit Tests for Riverpod controllers and Widget Tests for the UI.
- **Docker:** Dockerize the backend properly with a `docker-compose.yml` for zero-friction local setups.

---

## 🤖 AI Usage Note
AI was utilized to:
- Generate repetitive boilerplate code for Freezed models and Riverpod providers.
- Scaffold the basic Express REST API structure and SQL seed scripts quickly.

*Caught & Fixed:* An AI assistant initially suggested using a local SQLite file for the backend. Because the hackathon rules strongly favored demonstrating scalable backend skills and robust concurrency, I intervened and shifted the architecture to use a professional PostgreSQL setup, ensuring transactions handled the double-booking constraint flawlessly in a real cloud environment.
