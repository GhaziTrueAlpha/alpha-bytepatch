# Bytepatch: aligned-block binary delta patches with SHA-256 trailers

> Shipping full binary releases or firmware images for every tiny change wastes bandwidth. Bytepatch builds compact delta patches using block-copy and insert operations, then applies them with strict bounds checking and a SHA-256 digest trailer so corrupted patches fail loudly.

**Stack:** Zig

**Status:** v0.14.0 development checkpoint (2025-01-24)

## Recent checkpoints
- v0.9.0 (2021-06-20): polish extend matched COPY runs byte-by-byte beyond the initial block implementation notes in DEVLOG
- v0.10.0 (2023-10-14): extend matched COPY runs byte-by-byte beyond the initial block
- v0.11.0 (2024-11-23): verify SHA-256 trailer during apply and reject corrupted patches
- v0.12.0 (2024-12-03): document polish CLI usage, error reporting, and distinct exit codes implementation notes in DEVLOG
- v0.13.0 (2025-01-21): polish CLI usage, error reporting, and distinct exit codes
- v0.14.0 (2025-01-24): capture add roundtrip test proving shared region patches shrink output implementation notes in DEVLOG

## Next milestone
- v0.15.0: add roundtrip test proving shared region patches shrink output
