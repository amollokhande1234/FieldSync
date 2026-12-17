# Field Visits

A small Flutter visit logger for field agents with unreliable signal. Record a shop visit with an optional shop-front photo, see today's visits, and open any visit to review its time, outcome, notes, photo, and sync history. Visit data is saved to SQLite before any network request; sync uses an injectable fake API.

## Run

`flutter pub get && flutter run`

## Tests

`flutter test` (covers UTC/photo-path persistence plus successful sync, failed sync, retry after transient failures and a lost response, partial failure, and concurrent sync calls).

## Structure and decisions

The code uses a small Clean Architecture split: `models/`, `data/` for SQLite and the fake API, `domain/` for the repository contract and use case, and `presentation/` for the single visits Cubit and screens. Photos can be captured with the camera or selected from the gallery, then copied into app-owned storage; the visit database stores the durable photo path. SQLite is the source of truth. Device-generated UUIDs are idempotency keys; the fake server ignores duplicate IDs when a response is lost. The visit detail view refreshes as sync state changes and shows the server-confirmed sync time; photos can be opened full-screen. Attempts, last-attempt timestamps, and successful sync times persist in SQLite, so capped exponential backoff with jitter survives restarts. A single-flight guard prevents overlapping sync loops. Connectivity is only a hint to try syncing; a successful upload is the reachability check. Uploads time out after five seconds, and a failing visit does not block the rest.

## Simulate network conditions

Configure `FakeVisitApi` in `lib/main.dart`: `failureRate` defaults to 0.4, `responseLossRate` defaults to 0.05, `latency` defaults to 500 ms, and `offline: true` forces upload failures. The fake server keeps an in-memory map keyed by visit ID so duplicate protection is visible in tests.

## Where I stopped

Sync runs while the app is open and resumes on app foreground. The next improvement would be OS-level background scheduling (WorkManager on Android and BGTaskScheduler on iOS) so queued visits can sync while the app is closed.
