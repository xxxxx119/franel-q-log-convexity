# Provenance and release integrity

The formal project in this release is the verified project from the submitted `FranelProof.zip`. All 12 `Franel/*.lean` modules, the root `Franel.lean`, the fixed toolchain and dependency manifests, and the two Lean certificate generators are byte-for-byte unchanged. Exact hashes are recorded in [source-integrity.json](source-integrity.json).

The submitted archive is identified by SHA-256:

```text
134b2e1717840322a1fa2aa4a1d7f8a5e29a0b56e03801f1b1c00c4d2890400e
```

The publication package adds the revised manuscript, explanatory documentation, supplementary certificate files, and verification records. The manuscript has been updated to describe the completed formalization; it is not represented as identical to the earlier draft.

## Verification records

The Windows text records are copied from the submitted archive. The Linux records come from a separate source build and export recheck in the pinned Linux environment. In the public Linux logs, only the absolute local toolchain path and absolute export-file path have been replaced by the portable command `lake` and the filename `franel-theorems.ndjson`. The status, timing, theorem text, axiom reports, and proof-checker results are retained. Both the original and published log hashes are recorded in the integrity JSON.

The original Windows batch `leanchecker -v Franel` exited abnormally. The records retain that fact alongside the successful checks of all 12 modules and the successful export check. A separate Linux source build, theorem audit, and export check succeeded. The exported proof is approximately 99 MB and can be regenerated using [REPRODUCE.md](../REPRODUCE.md); it is not included in this package.

No third-party dependency trees, compiled caches, private account data, or local absolute paths are required for reproduction. Upstream dependency revisions are fixed in `lake-manifest.json`.

## Version

The publication version is `public-v1`, dated 1 December 2026. A release checksum list identifies the packaged files. The first public proof commit is `9668a29dba1b999757223cb3cc1d0be073fe5417` in [the source repository](https://github.com/xxxxx119/franel-q-log-convexity). The archival DOI assigned to this release is `10.5281/zenodo.24703522`. Subsequent publication metadata and Markdown presentation changes do not alter the verified formal project.
