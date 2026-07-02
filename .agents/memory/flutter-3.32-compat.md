---
name: Flutter 3.32.0 API Compatibility Patches
description: API differences between Flutter 3.32.0 (Nix) and Flutter 3.35.0+ (project target) that required code patching
---

## Rule
The Nix environment provides Flutter 3.32.0 but this project targets Flutter >=3.35.0. The following API differences require patches to the codebase when running on 3.32.0:

1. **`SwitchListTile.adaptive` — `activeThumbColor` param**: Added in 3.35.0. Remove the parameter and its value when on 3.32.0. Beware multi-line values like `activeThumbColor:\n    FlutterFlowTheme.of(context).primary,` — removing only the first line leaves a dangling value that becomes a spurious positional argument.

2. **`DropdownButtonFormField` — `initialValue` param**: Added in 3.35.0. Remove the parameter (and any continuation lines if multi-line) when on 3.32.0.

3. **`AlwaysStoppedAnimation<Color>(value)`**: Takes a required positional argument. Do not accidentally remove it while cleaning up stray lines from other fixes.

**Why:** Nix cannot provide Flutter 3.35.0; direct Flutter download (1.4GB) times out in Replit. Must patch code for 3.32.0 API surface.

**How to apply:** When compilation fails with "No named parameter 'initialValue'" or "Too many positional arguments" on SwitchListTile.adaptive, search across all widget files and apply targeted removal.
