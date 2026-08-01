# Circle Marketplace (Flutter)

Mobile client for the Circle Marketplace assignment.

## Run

1. Start the backend (`cd ../backend && npm run dev`).
2. From this folder:

```bash
flutter pub get
flutter run
```

Override API host for a physical device:

```bash
flutter run --dart-define=API_BASE_URL=http://<LAN-IP>:4000
```

See the root [README](../README.md) for architecture, screens, and the Loom demo script.
