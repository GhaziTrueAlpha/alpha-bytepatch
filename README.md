# Bytepatch: aligned-block binary delta patches with SHA-256 trailers

Shipping full binary releases or firmware images for every tiny change wastes bandwidth. Bytepatch builds compact delta patches using block-copy and insert operations, then applies them with strict bounds checking and a SHA-256 digest trailer so corrupted patches fail loudly.

**Stack:** Zig  
**Edition:** Public  
**Maintainer:** Alpha Insiders

## Features
- Diff mode indexes 16-byte aligned blocks and emits COPY plus INSERT operations with forward match extension
- Apply mode reconstructs outputs from an old file and verifies a SHA-256 digest trailer
- LEB128 varint encoding with overflow guards and strict bounds checks on every operation
- Memory and output caps protect the CLI from malformed or amplification-style patches

## Quick start
```bash
zig build-exe src/main.zig -O ReleaseSafe -femit-bin=bytepatch; ./bytepatch diff old.bin new.bin change.zbp; ./bytepatch apply old.bin change.zbp restored.bin
```

## Project layout
- `CHANGELOG.md`
- `LICENSE`
- `README.md`
- `VERSION`
- `docs/DEVLOG.md`
- `src/main.zig`
- `src/patch.zig`
- `src/patch_tests.zig`

## Versioning
This repository follows a versioned commit timeline: each commit in the history records a concrete milestone, starting from 0.1.0 up to v1.0.0. See `CHANGELOG.md` for the full release timeline.

## License
MIT © 2026 Alpha Insiders
