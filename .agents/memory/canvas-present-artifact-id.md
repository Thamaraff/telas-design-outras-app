---
name: presentArtifact artifactId format
description: Correct artifactId value to pass to presentArtifact for mockup-sandbox
---
# presentArtifact artifactId must be the fully-qualified id, not the slug

`presentArtifact({ artifactId, shapeIds })` rejects the bare slug (e.g. `"mockup-sandbox"`)
with `Artifact '<slug>' not found`. The accepted id is the prefixed form shown in the
error's "Available artifacts" list — for the mockup sandbox that is `"artifacts/mockup-sandbox"`.

**Why:** the slug passed to `createArtifact` is not the same as the registered artifact id.
**How to apply:** if presentArtifact errors with "not found", read the "Available artifacts"
list in the error and use that exact `id`. For the mockup sandbox it is `artifacts/mockup-sandbox`.
