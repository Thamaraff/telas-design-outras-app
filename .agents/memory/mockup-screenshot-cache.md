---
name: Screenshot tool caches by URL
description: Why a mockup preview can look blank/stale in screenshots and how to force a fresh capture
---

The `screenshot` tool with `type: external_url` (Firecrawl-backed) caches results keyed by the exact URL. If the first capture of a preview URL happens during a dev-server reload (e.g. vite "optimized dependencies changed. reloading" right after a restart or first lucide-react optimization), it caches a blank/white image and returns that same blank on every retry — even after the code is fixed.

**Symptom:** one preview route renders blank white (not even the page background) while a sibling route on the same kit renders fine. Reducing the component to nothing still shows blank.

**Fix:** append a unique throwaway query param to bust the cache, e.g. `.../preview/group/Component?cb=991`. The mockup preview ignores unknown query params. Change the value each time you want a guaranteed-fresh capture.

**Why:** saves a long false-positive debugging hunt for a "render error" that does not exist.
