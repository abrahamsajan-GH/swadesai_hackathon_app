# QuickSlot

A premium sports slot booking app built with Flutter (Feature-first Clean Architecture, Riverpod) and a custom Node.js Express backend with PostgreSQL.

## Setup Steps

### Backend
1. Ensure you have Node.js and PostgreSQL (or a remote Postgres URL like Neon/Supabase) ready.
2. Navigate to `/server`.
3. Run `npm install`.
4. Copy `.env.example` to `.env` and set your `DATABASE_URL`.
5. Run `npm run init-db` to create the schema and seed venues/slots.
6. Run `npm start` to start the REST API on port 3000.

### Flutter App
1. Ensure the Flutter SDK is installed and `flutter doctor` is clean.
2. Update the `baseUrl` in `lib/core/network/api_endpoints.dart` if your backend isn't running on `localhost:3000` (e.g., set to your computer's IP for a physical device or `10.0.2.2` for Android Emulator).
3. Run `flutter pub get`.
4. Run `flutter run`.

## Architecture Note
This project uses a **Feature-first Clean Architecture** for the Flutter client and a minimal but highly robust Node.js + Express backend.
- **Backend:** Uses raw SQL with `pg` to guarantee absolute concurrency safety (no double booking). A Postgres `UNIQUE(slot_id)` constraint combined with a transaction and `SELECT ... FOR UPDATE` ensures atomicity.
- **Frontend:** State is managed via Riverpod (`FutureProvider` and `StateNotifierProvider`). Features are segregated into `data` (models, repositories) and `presentation` (controllers, pages) layers.

## Scope Decisions (What was cut and why)
- **Full Authentication:** Cut in favor of a light `X-User-Id` header (via a dropdown in the UI) to focus entirely on the core booking experience and concurrency rules, as permitted by the instructions.
- **Complex Animations:** Focused on premium styling (colors, glassmorphic layout) and core state handling rather than complex micro-animations due to time constraints.

## With One More Day
- Implement Websockets for real-time slot status updates across all connected devices without manual refreshing.
- Implement a local SQLite offline cache for "My Bookings" using `sqflite`.
- Add comprehensive Unit Tests and Widget Tests.
- Dockerize the backend properly with a `docker-compose.yml` for zero-friction setup.

## AI Usage Note
AI was used to:
- Generate boilerplate code for Freezed models and Riverpod providers.
- Scaffold the basic Express REST API structure and SQL seed scripts quickly.

*Caught & Fixed:* AI initially suggested using SQLite locally, but because the rules strongly favored demonstrating scalable backend skills, I caught it and shifted the architecture to use a professional PostgreSQL setup, ensuring transactions handled the concurrency constraint flawlessly.
