# Termux bridge security and verification

## Current connection contract

The Android app sends ordinary chat messages to the existing Termux gateway:

- URL: `http://127.0.0.1:8765/voice`
- Method: `POST`
- JSON body: `{"token":"<local-token>","text":"<message>"}`
- Successful response: `{"ok":true,"reply":"<assistant-reply>" }`

The existing JARVIS app continues to handle device-action intents locally. Only ordinary chat turns are routed through this bridge when the setting is enabled.

## Security behavior added

The Flutter client now validates the destination before sending the token. It permits only `localhost`, `127.0.0.1`, or IPv6 loopback `::1`, and only the exact `/voice` path. It rejects LAN/public hosts, URL credentials, query strings, fragments, and other paths. Messages must contain 1–2000 characters, matching the existing Termux gateway's limit.

This is intentionally a same-device connection. Do not change the URL to a public IP, tunnel URL, or another device's LAN address. The token remains in the JSON body for compatibility with the existing Termux endpoint.

## Android setup

1. Start the existing Termux voice gateway on the same Android phone.
2. In the JARVIS app, open **Settings → JARVIS Settings → Termux Gemini Brain Connection**.
3. Keep the URL as `http://127.0.0.1:8765/voice`.
4. Enter the token configured by your installed Termux voice gateway. Retrieve it from the actual gateway configuration on your phone; its storage location is not verified by this repository. Never upload the token to GitHub.
5. Save the connection, then enable **Use my Termux JARVIS brain**.
6. Ask a normal conversational question. Device-control commands should continue to use the app's local handlers.

Never commit the token, Termux configuration, database, or bot logs to this repository.

## Verification status

The endpoint validation tests are in `test/termux_bridge_service_test.dart`. The latest CI run passed Flutter tests and produced the release APK artifact. The GitHub Actions workflow runs on pull requests targeting `main` and validates the Flutter tests before building the Android APK. A passing CI build does not prove the Termux server is running or that the phone-to-Termux request succeeds; that final runtime check must be performed on the Android device.

## Important distinction

This app-to-Termux bridge does not, by itself, connect a ChatGPT browser conversation to the Android shell. A separate authenticated relay would be needed for that workflow. Do not expose a general-purpose shell endpoint to the network.
