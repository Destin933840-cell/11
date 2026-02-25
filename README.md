# Realtime Bilingual Chat MVP (Flutter)

This repository contains a minimal Flutter client for a realtime bilingual chat app.

## Features

- WebSocket chat connection
- Sends message payloads with source/target language
- Displays original + translated text in each bubble
- Simple reconnect and loading/error states

## Structure

- `lib/main.dart`: App entrypoint
- `lib/pages/chat_page.dart`: Chat UI and socket integration
- `lib/models/chat_message.dart`: Message model
- `lib/services/ws_service.dart`: WebSocket client wrapper

## Setup

1. Create a Flutter app in this directory (or copy `lib/` into your app).
2. Add dependency in `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  web_socket_channel: ^2.4.0
```

3. Replace server URL in `lib/services/ws_service.dart` if needed.
4. Run:

```bash
flutter pub get
flutter run
```

## Expected message protocol

Client send:

```json
{
  "type": "message",
  "roomId": "room1",
  "userId": "me",
  "fromLang": "zh",
  "toLang": "th",
  "text": "你在做什麼？"
}
```

Server response (example):

```json
{
  "type": "message",
  "original": "你在做什麼？",
  "translated": "คุณกำลังทำอะไรอยู่?",
  "senderId": "me"
}
```
