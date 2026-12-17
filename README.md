# Field Visits – Offline-First Flutter App

A small Flutter visit logger built for field agents working in areas with unreliable network connectivity.

The app allows agents to record shop visits, optionally attach shop-front photos, review daily visits, and synchronize pending records when connectivity becomes available.

## 🎥 App Demo

Watch the demo video to see the application in action, including visit creation, photo capture, visit details, and offline synchronization.

[▶ Watch Field Visits App Demo](assets/demo/field-visits-demo.mp4)

## Features

- Record shop visits with outcome and notes.
- Capture shop-front photos using the camera or gallery.
- View today's visits.
- Open individual visits to review details.
- Track synchronization status and history.
- Work offline with local SQLite persistence.
- Automatically retry failed synchronization attempts.
- Handle duplicate uploads safely using UUID-based idempotency keys.
- Support transient failures and lost API responses.

## Run

```bash
flutter pub get
flutter run
```

## Tests

Run the test suite:

```bash
flutter test
```

Tests cover:

- UTC and photo-path persistence.
- Successful synchronization.
- Failed synchronization.
- Retry after transient failures.
- Lost API responses and duplicate protection.
- Partial synchronization failures.
- Concurrent synchronization calls.

## Architecture & Technical Decisions

The project follows a lightweight Clean Architecture approach.

```text
lib/
├── models/
├── data/
│   ├── database/
│   └── api/
├── domain/
│   ├── repositories/
│   └── usecases/
└── presentation/
    ├── cubit/
    └── screens/
```

**Key implementation decisions:**

- SQLite acts as the single source of truth.
- Visit records are saved locally before any network request.
- Photos are copied into app-owned storage, with their durable paths stored in SQLite.
- Device-generated UUIDs serve as idempotency keys.
- The fake server ignores duplicate visit IDs when responses are lost.
- A single Visits Cubit manages application state.
- Visit details refresh as synchronization state changes.
- Sync attempts, last-attempt timestamps, and successful sync timestamps persist in SQLite.
- Capped exponential backoff with jitter handles retries across app restarts.
- A single-flight guard prevents overlapping synchronization loops.
- Upload requests time out after five seconds.
- Individual failures do not block other visits.

## Simulating Network Conditions

Configure `FakeVisitApi` in `lib/main.dart`.

| Parameter          | Default |
| ------------------ | ------- |
| `failureRate`      | 0.4     |
| `responseLossRate` | 0.05    |
| `latency`          | 500 ms  |
| `offline`          | false   |

Set `offline: true` to simulate complete upload failure.

The fake server maintains an in-memory map keyed by visit ID to demonstrate duplicate protection.

## Current Limitations & Future Improvements

Currently, synchronization runs while the app is open and resumes when the app returns to the foreground.

**Planned improvement:**

- Android background synchronization using WorkManager.
- iOS background synchronization using BGTaskScheduler.
- More robust OS-level background scheduling when the application is closed.

## Tech Stack

- Flutter
- Dart
- SQLite
- Flutter Bloc / Cubit
- Camera & Gallery integration
- Fake injectable API
- Flutter Test

---

**Project Focus:** Offline-first architecture, reliable local persistence, idempotent synchronization, retry mechanisms, and maintainable Flutter application structure.
