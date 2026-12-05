# Camfix frontend map

## Working scope

This project chat covers Camfix frontend work only. Keep feature changes inside the frontend owners listed below. Do not change `Backend/` or `Database/` unless the user explicitly asks for backend or data work. The checkout opened in VS Code is `C:\Users\AUB\Desktop\Camfix(frontend)\CamFix`, branch `ui-update`.

## Frontend owners

### `Camfix_App/` — customer mobile app (Flutter)

- `lib/main.dart`: app bootstrap, app-wide `MaterialApp`, route table.
- `lib/screens/`: customer screens and flows (sign-in/up, home/services, search, provider, booking/payment, tracking/maps, chat, profile, preferences, notifications, support).
- `lib/widgets/`: shared UI controls and components (buttons, text fields, nav, OTP, map, avatars, banners, logo).
- `lib/models/`: customer-facing data models (users, providers, services, quotes, bookings/tracking, chat, payments, notifications, favorites).
- `lib/services/`: API clients, auth, device location, maps/directions/geocoding, connectivity, local stores, profile images, and web-specific wrappers.
- `lib/theme/`: app theme.
- `lib/l10n/`: Khmer/English strings.
- `lib/app_settings.dart`: persisted app-wide language/theme settings.
- `assets/images/`: app image assets.
- `android/`: Android host and build config. `settings.gradle.kts` pins Android/Flutter/Kotlin plugins; `gradle/wrapper/gradle-wrapper.properties` pins Gradle; `app/build.gradle.kts` configures app ID, SDK levels, and maps key. Keep versions compatible with installed Flutter SDK.
- `ios/`, `linux/`, `macos/`, `web/`, `windows/`: Flutter platform shells/build config; edit target platform only when frontend behavior or packaging needs it.
- `test/`: Flutter widget and feature tests.
- `screenshots/`: UI captures/reference artifacts.
- `pubspec.yaml` / `pubspec.lock`: Flutter package and asset declarations/lockfile.

### `Camfix_Technician/` — technician mobile app (Flutter)

- `lib/main.dart`: bootstrap and route table.
- `lib/screens/`: technician sign-in/registration, verification, job/home, quote, chat, service listings, profile, location, and notification flows.
- `lib/widgets/`: reusable technician UI controls.
- `lib/models/`: technician profile, job, quote, chat, listing, and notification models.
- `lib/services/`: technician API/auth, location reporting, chat, notifications, profile image, and local token storage.
- `lib/theme/`, `lib/l10n/`, `lib/app_settings.dart`: theme, language strings, and persisted settings.
- `android/`, `web/`, `windows/`: platform shells/build configuration.
- `test/`: Flutter widget/feature tests.
- `screenshots/`: UI captures/reference artifacts.
- `pubspec.yaml` / `pubspec.lock`: Flutter package declarations and lockfile.

### `admin/` — admin web app (React + TypeScript + Vite)

- `src/main.tsx`: browser entry point.
- `src/App.tsx`: route table.
- `src/pages/`: login, dashboard, technicians, jobs, map, users, and pricing pages.
- `src/components/`: shared layout, forms, modal, status badge, technician card.
- `src/auth/`: auth context and route guard.
- `src/api/`: typed HTTP client and dashboard/jobs/technicians API calls.
- `src/lib/`: small shared helpers such as formatting.
- `src/index.css`: global styles.
- `index.html`, `vite.config.ts`, `tsconfig.json`: web entry/build configuration.
- `package.json` / `package-lock.json`: scripts and dependency lock.
- `.env.example`: admin environment variable template; never put secrets in it.

## Other repository folders

- `CamFix/images/`: shared or legacy image assets; inspect before reusing.
- `.vscode/`: editor/workspace settings.
- `.claude/`: repository-local assistant configuration and launch metadata.
- `Backend/` and `Database/`: server and schema/migrations; outside this chat's frontend scope.

## Change briefing convention

For each frontend change, report the exact changed path(s), what each path owns, what changed, and how it was checked. Update this map if a frontend folder's responsibility changes or files are moved/added in a way that changes ownership.
