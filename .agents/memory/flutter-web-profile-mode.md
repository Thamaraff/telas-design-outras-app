---
name: Flutter Web DDC Replit Proxy Fix
description: DDC debug mode fails silently through the Replit proxy; --profile mode is the fix
---

## Rule
Flutter web in debug mode uses DDC (Dart Development Compiler) which splits the app into hundreds of JS modules loaded via requirejs. In Replit, the browser accesses these modules through the janeway.replit.dev proxy. One or more modules fail to evaluate through the proxy (browser fires `HTMLScriptElement.onScriptError` for `web_entrypoint.dart`), causing a completely silent white screen.

## Fix
Use `--profile` flag in the workflow command:
```
flutter run -d web-server --web-port 5000 --web-hostname 0.0.0.0 --profile
```

This compiles to a single `build/web/main.dart.js` via dart2js — no requirejs, no multi-module loading chain. The first compile takes ~75s for this project.

**Why:** DDC splits into 120+ interdependent JS modules. The requirejs chain fails silently through the Replit reverse proxy without any console.error (browser reports it as `Script error for "web_entrypoint.dart"`). Profile mode uses dart2js to produce one monolithic JS file, bypassing the problem entirely.

**How to apply:** When browser logs show `Script error for "web_entrypoint.dart", needed by: main_module.bootstrap` and a white screen persists despite all HTTP status checks being 200, switch to `--profile`.

## Notes
- `--web-renderer html` was REMOVED in Flutter 3.22+. Do NOT use it.
- CanvasKit renders to `<canvas>` — headless screenshot tools show white even when the app renders correctly. The CPU-only warning in browser logs confirms the engine IS running.
- Local CanvasKit assets are in `build/web/canvaskit/` but the bootstrap loads from gstatic CDN by default (because `engineRevision` is set in buildConfig). This is fine.
