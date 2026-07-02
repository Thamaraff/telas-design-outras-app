---
name: mockup-sandbox asset paths must be base-aware
description: How to reference public/ images from mockup components so they survive base-path changes
---

In `artifacts/mockup-sandbox`, vite is configured with `base: process.env.BASE_PATH` (required env). Components are served under a dynamic base (e.g. `/__mockup/`).

**Rule:** reference files in `public/` via `import.meta.env.BASE_URL`, not a hardcoded prefix.
Example helper: `const asset = (p) => `${import.meta.env.BASE_URL}${p.replace(/^\//,"")}``; then `asset("images/logo.png")`.

**Why:** hardcoding `/__mockup/images/...` works in the current preview URL but breaks if BASE_PATH changes. `App.tsx` already uses `import.meta.env.BASE_URL` as the convention.
**How to apply:** any `<img src>` / asset URL inside mockup components.
