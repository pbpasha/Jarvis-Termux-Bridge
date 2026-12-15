# Termux bridge patch

This is a source-level integration patch for the supplied Flutter JARVIS project.

## What changed
- Added `lib/services/termux_bridge_service.dart` to POST authenticated voice requests.
- Added Termux bridge enabled/URL/token preferences to `SettingsService`.
- Added a Termux Gemini Brain Connection card to JARVIS settings.
- Routed `JarvisIntentType.chat` turns through the bridge only when the setting is enabled. Existing local command handlers and other intent types remain unchanged.

## Existing Termux API contract used
- URL default: `http://127.0.0.1:8765/voice`
- Method: POST
- JSON: `{ "token": "...", "text": "..." }`
- Success: `{ "ok": true, "reply": "..." }`

## Setup after a successful Android build
1. Keep the existing Termux bot running so its voice bridge is listening on port 8765.
2. Open JARVIS Settings > Termux Gemini Brain Connection.
3. Enter the exact token from `~/bot/voice_token.txt` in Termux.
4. Save the connection, then enable “Use my Termux JARVIS brain”.
5. Test with an ordinary conversational question. Local device actions are not routed through this bridge.

## Important limits
- The source patch has now passed Flutter tests and produced a release APK in GitHub Actions. The APK has not yet been installed or runtime-tested on the Android phone.
- Flutter/Dart and Android SDK build tools were not available in the preparation environment, so compilation and runtime connectivity remain unverified.
- The token is stored in this app's SharedPreferences (private app storage), not encrypted by this patch. Do not share the APK or token casually.
- The supplied project already contains `android:usesCleartextTraffic="true"`; the local HTTP URL relies on that existing setting.
- This patch does not modify the Termux bot or its files.


Build safety updates: the CI workflow generates the missing Gradle wrapper in its temporary runner workspace. The Android applicationId is changed to `com.privateagent.private_agent.termuxbridge` so the new build can be installed alongside the original JARVIS APK.
