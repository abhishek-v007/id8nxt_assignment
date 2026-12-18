# FieldVisit

A Flutter mobile app for logging shop visits without a network connection. The API is simulated. Use sample data.

## Run

Developed with Flutter 3.27.0 and Dart 3.6.0. Install the Flutter SDK and Android toolchain or use Xcode on macOS for iOS. Start an emulator or connect a mobile device. From the project root run

```sh
flutter doctor
flutter pub get
flutter devices
flutter run
```

Select an Android or iOS device if prompted. No server, account or API key is needed.

```sh
dart format lib test
flutter analyze
flutter test
```

Tests use an in-memory store, zero API latency and Flutter's virtual clock. Native SQLite and connectivity plugins require device verification.

## Design

- Models define a visit, four outcomes and four sync states. The UUID is assigned once per save.
- Views and widgets render Material 3 screens. Provider exposes VisitController, a ChangeNotifier that coordinates form saves, database reads, connectivity, lifecycle events and local midnight refreshes.
- DatabaseService owns the SQLite visits table in field_visit.db. A successful insert commits a pending visit before the controller requests upload. UI reads use local midnight through the next local midnight (exclusive), converted to UTC for comparison. Pending totals include syncing and failed visits.
- SyncService scans all dates oldest first. A single worker coalesces overlapping triggers. It writes syncing before sending and records synced with a timestamp on success. Failures stay in SQLite with an incremented retry count and attempt timestamp. Opening the database returns interrupted uploads to pending.
- Launch, resume, reconnect and save request a pass. A failed row waits 2, 4, 8, 16 and then 30 seconds between attempts. Retry bypasses the delay for that row while online. Pausing stops scheduling new uploads. An in-flight request may finish. Connectivity describes an available transport. The API result determines success.

## Manual checks

1. Disable connectivity. Open Log a visit and try an empty form. Enter a shop, choose an outcome, add notes and save. Confirm one pending card.
2. Force close and reopen offline. Confirm the same visit and notes. Restore connectivity and check that the synced count increases once.
3. Online, save **Retry Market**. After 800 ms the first attempt fails. Wait for automatic recovery or tap Retry. Confirm one synced card.
4. Save **Fail Market**. Repeated requests fail. Check that manual retry keeps one failed card and another ordinary shop still syncs. Prefix checks are case-insensitive. Other names succeed after 800 ms.
5. Save offline before local midnight. After midnight reopen online. In Android Studio Database Inspector check the previous day's row in visits for syncedAt. Today's list should exclude it.
6. Force stop during an upload and reopen. Check that the row leaves syncing and retains its original UUID.

7. Offline, tap **Take shop photo**. Check the preview, retake and remove it, then attach a new photo and save. Reopen offline and tap the card photo to view it full size. Canceling a retake should keep the previous photo.

Photos are optional. The app copies each saved photo into private application storage and stores its filename in SQLite. Photos stay on the device. The simulated API does not upload image files.

## Limits and production work

Foreground sync only. The fake API deduplicates by UUID in process memory and loses its records on restart. Local synced status persists. There is no real remote delivery, history browser, or authentication.

For production, enforce a unique visit UUID on the server and return the original result on replay, including when a client times out after the server commits. Schedule persistent OS background jobs and monitor the age and failure counts of outstanding visits.






## App Demo

  Watch the App Demo Link : [https://drive.google.com/drive/folders/1F2gDFIFKXfjMaMxb_Xu_taN8xyGFFIcH?usp=sharing
](https://drive.google.com/file/d/1PIUcm58HRzmaB_XfJqbp2dkozZ7vuwFb/view?usp=drive_link)
