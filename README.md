# CS Puzzles

A Flutter app with an embedded **Blockly** visual block editor.

---

## Current Status (`blockly-tests` branch)

A minimal working Blockly prototype has been added so collaborators can run the editor, inspect serialized workspace JSON, and build puzzles on top of it.

### Changes Made So Far

| File | What Changed |
| :--- | :--- |
| `frontend/assets/blockly/index.html` | Added the Blockly web workspace with a starter flyout toolbox (`controls_repeat_ext`, `math_number`, `text_print`, `text`) and a `getWorkspaceJson()` JS helper using `Blockly.serialization.workspaces.save(workspace)`. |
| `frontend/lib/widgets/blockly_editor.dart` | Added the `BlocklyEditor` widget that loads `assets/blockly/index.html` inside a WebView and exposes a `Future<String> Function()` callback (`onReady`) to fetch the workspace JSON. Uses `webview_flutter` on mobile and `webview_windows` on Windows. |
| `frontend/lib/screens/game_screen.dart` | Implemented `GameScreen` with `BlocklyEditor` on top, a **Run** button in the middle, and a scrollable output area displaying the returned workspace JSON. |
| `frontend/lib/main.dart` | Updated `MyApp.home` from `MyHomePage` to `GameScreen`. |
| `frontend/pubspec.yaml` | Added `webview_flutter: ^4.2.1` and `webview_windows: ^0.4.0`, and registered `- assets/blockly/` under `flutter.assets`. |
| `frontend/pubspec.lock` & generated plugin registrants | Updated automatically by `flutter pub get` (Linux, macOS, and Windows registrant files). |

### Still Placeholder / Not Yet Implemented
- Other screens in `frontend/lib/screens/` (`home_screen.dart`, `login_screen.dart`, `selection_screen.dart`, `settings_screen.dart`) are empty.
- Services in `frontend/lib/services/` (`auth_service.dart`, `data_service.dart`) are empty.
- Firebase Dart packages and `firebase.json` Hosting target (`y/`) are not yet wired to `frontend/build/web`.
- `frontend/test/widget_test.dart` is still the default counter smoke test and needs to be updated.

---

## Project Structure

```text
puzzles-app/
├── firebase.json            # Firebase Hosting config (currently serves y/)
├── .firebaserc              # Default Firebase project (cs-puzzles)
└── frontend/
    ├── assets/blockly/
    │   └── index.html       # Embedded Blockly workspace & JS bridge
    ├── lib/
    │   ├── main.dart        # App entry point (opens GameScreen)
    │   ├── screens/
    │   │   └── game_screen.dart
    │   ├── services/        # Empty placeholders for auth & data
    │   └── widgets/
    │       └── blockly_editor.dart
    └── pubspec.yaml
```

---

## Running Locally

```powershell
cd frontend
flutter pub get
flutter run
```

To preview just the Blockly page in a browser without Flutter:

```powershell
start frontend\assets\blockly\index.html
```

---

## Notes for Collaborators

- **Adding/changing starter blocks:** Edit the `toolbox.contents` array in `frontend/assets/blockly/index.html`.
- **Reading the user's blocks in Dart:** Pass an `onReady` callback to `BlocklyEditor` to receive `getWorkspaceJson`, which returns Blockly's serialized JSON string.
- **Offline support:** `index.html` currently loads `blockly.min.js` from `https://unpkg.com/blockly/blockly.min.js`. Download it into `frontend/assets/blockly/` when ready to support offline use.
- **Pending cleanup:**
  - `frontend/lib/widgets/blockly_editor.dart` references `defaultTargetPlatform` (from `package:flutter/foundation.dart`), which should be imported if you see a compiler error.
  - `frontend/lib/screens/game_screen.dart` still has an unused `webview_flutter` import that can be removed.
