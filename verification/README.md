# Verification records

These are recorded outcomes, not substitutes for rebuilding the proof. The exact commands and fixed environment are described in [REPRODUCE.md](../REPRODUCE.md).

| Environment | Complete source build | Theorem and axiom audit | Export recheck |
|---|---|---|---|
| Windows x86_64 | Exit 0, including a fresh-directory build | Exit 0; standard three-axiom list | Exit 0; official Lean kernel accepts |
| Linux x86_64 | Exit 0, built from the unchanged submitted sources | Exit 0; standard three-axiom list | Exit 0; official Lean kernel accepts |

The two main theorems report `[propext, Classical.choice, Quot.sound]`. The export check replays declarations through the official Lean kernel from an empty environment; it does not introduce a different kernel implementation.

The Windows batch module-prefix check exited abnormally (`-1073741819`). All 12 modules subsequently passed individual checks, and the exported proof passed. Both the abnormal result and the successful checks are included. The cause of that batch checker failure has not been diagnosed.

The Windows records are retained from the submitted proof bundle. Some historical entries refer to its `input/` directory and earlier build directories. The publication places the certificate data in `certificates/` and supporting programs in `scripts/` instead. Linux absolute local paths were normalized as documented in [provenance/](../provenance/). The formal sources and dependency pins were not modified.

The export was 99,046,861 bytes. The Linux export SHA-256 was:

```text
ebcaef541907bf1db35df61eb2a03ee55733e759ea71c6ff98397066e1e70d71
```

The export is regenerated on demand and is not bundled with this release.
