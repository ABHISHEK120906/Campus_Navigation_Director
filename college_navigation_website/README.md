# MITAOE Campus Navigator — College Navigation Website

A responsive **Flutter Web** application built in Dart for **MIT Academy of Engineering (MITAOE), Alandi (D.), Pune**, helping students, faculty, and visitors locate classrooms, laboratories, tutorial rooms, workshops, and campus buildings.

---

## Features

- **Home Landing Page**: Campus branding, instant hero search bar, quick navigation shortcuts, verified dataset statistics, and featured building cards.
- **Explore Locations Directory**: Instant offline-capable search across **143 verified campus records** (**5 buildings** + **138 rooms/labs**) by room name, room number, building, or category (`Buildings`, `Classrooms`, `Laboratories`, `Tutorial Rooms`, `Other Campus Facilities`).
- **Location Details Page**: Complete room/building metadata including building, floor, room number, programme/area description, unique QR Code ID (with one-click copy), verified GPS coordinates (when available), and entrance instructions.
- **Interactive Campus Map (Google Maps JavaScript API)**:
  - Displays verified markers ONLY for buildings with verified GPS coordinates:
    - **D Wing**: `18.675210, 73.892604`
    - **A Wing**: `18.675001, 73.892382`
    - **Design Building**: `18.674662, 73.891744`
    - **H Wing**: `18.675624, 73.892328`
  - **Important Entrance Rule**: **E Building (E Wing)** can **only be accessed through Design Building**. Selecting E Building or any `E-*` room highlights the Design Building entrance with clear guidance.
  - **Unmapped Wings**: **B Wing** and **F Wing** do not have verified GPS coordinates; no fake coordinates or map markers are created for them.
- **Browser QR Code Scanner**: Requests Chrome camera permission via `mobile_scanner`, resolves scanned QR IDs to campus locations, handles unknown/invalid QR codes gracefully, and includes manual QR ID / room search fallback.
- **Responsive UI & Light/Dark Mode**: Adapts cleanly across desktop, tablet, and mobile viewports with a built-in Light/Dark theme toggle.

---

## Technology Stack

- **Framework**: Flutter Web (Dart)
- **Target Browser**: Google Chrome
- **Static Data**: `assets/data/locations.json` (offline-ready after initial load; no backend or SQLite)
- **Maps Integration**: Google Maps JavaScript API via `dart:js_interop`, `package:web`, and `HtmlElementView`
- **QR Scanner**: `mobile_scanner` (Web `BarcodeDetector` / `zxing-wasm`)
- **State Management**: Built-in Flutter `ChangeNotifier` + `ListenableBuilder`

---

## Project Folder Structure

```text
college_navigation_website/
├── .gitignore
├── README.md
├── pubspec.yaml
├── assets/
│   └── data/
│       └── locations.json
├── web/
│   ├── index.html
│   ├── google_maps_bridge.js
│   ├── maps_config.example.js
│   └── maps_config.js          # Gitignored — local API key configuration
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── models/
│   │   └── location_model.dart
│   ├── services/
│   │   ├── location_service.dart
│   │   ├── map_service.dart
│   │   ├── map_service_stub.dart
│   │   └── map_service_web.dart
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── locations_screen.dart
│   │   ├── location_details_screen.dart
│   │   ├── map_screen.dart
│   │   └── qr_scanner_screen.dart
│   └── widgets/
│       ├── app_header.dart
│       ├── app_footer.dart
│       ├── location_card.dart
│       └── search_bar.dart
└── test/
    ├── location_service_test.dart
    └── widget_test.dart
```

---

## Environment Setup & Installation

1. Ensure **Flutter SDK** (with Web support enabled) and **Google Chrome** are installed:
   ```bash
   flutter doctor
   flutter config --enable-web
   ```
2. Navigate to the project folder and install dependencies:
   ```bash
   cd college_navigation_website
   flutter pub get
   ```

---

## Google Maps API Configuration

1. Open [Google Cloud Console](https://console.cloud.google.com/).
2. Create or select a project and enable **Maps JavaScript API** under **APIs & Services → Library**.
3. Create an API key under **APIs & Services → Credentials**.
4. **Restrict the Browser Key**:
   - Under **Application restrictions**, choose **Websites (HTTP referrers)**.
   - Add allowed referrers such as:
     - `http://localhost:*/*`
     - `http://127.0.0.1:*/*`
     - `https://<your-hosted-domain>/*`
   - Under **API restrictions**, restrict the key to **Maps JavaScript API**.
5. Copy the template config file and add your key locally:
   ```bash
   cp web/maps_config.example.js web/maps_config.js
   ```
   Edit `web/maps_config.js`:
   ```js
   window.CAMPUS_MAPS_CONFIG = {
     apiKey: "YOUR_RESTRICTED_GOOGLE_MAPS_API_KEY"
   };
   ```
   > **Security Note**: `web/maps_config.js` is listed in `.gitignore`. Never commit real API keys to GitHub. Without a valid configured key, the Campus Map page displays a setup notice instead of interactive map tiles.

---

## QR Scanner Requirements

- Browser camera access (`navigator.mediaDevices.getUserMedia`) requires a **secure context**:
  - `http://localhost` (works automatically during `flutter run -d chrome`), or
  - `https://` in production deployments (GitHub Pages, Netlify, Vercel).
- Grant camera permission when prompted by Google Chrome.
- If a device lacks a camera or permission is denied, use the built-in **Manual QR ID or Location Lookup** panel on the QR Scanner page.

---

## Running, Testing & Building

### Analyze & Run Tests
```bash
flutter analyze
flutter test
```

### Run Locally in Google Chrome
```bash
flutter run -d chrome
```

### Build Production Website
```bash
flutter build web
```
The compiled static website is output to `build/web/`.

---

## Deployment Instructions

Deploy the contents of `build/web/` to any static web host (remember to supply `maps_config.js` with an HTTP-referrer-restricted key during CI/CD or manual upload, and never commit `maps_config.js` to git):

### Option 1: GitHub Pages
1. Build with your repository base path:
   ```bash
   flutter build web --base-href /<repository-name>/
   ```
2. Publish the `build/web/` directory to your `gh-pages` branch (or configure GitHub Actions to deploy `build/web`).

### Option 2: Netlify
1. Build locally: `flutter build web`
2. Drag-and-drop `build/web/` into Netlify Drop, or set the Netlify publish directory to `build/web` and build command to `flutter build web`.
3. Add a `_redirects` file (`/* /index.html 200`) inside `web/` if using custom path routing.

### Option 3: Vercel
1. Run `flutter build web`.
2. Deploy `build/web/` via Vercel CLI:
   ```bash
   vercel --prod build/web
   ```
