# Bytepatch: aligned-block binary delta patches with SHA-256 trailers

> Shipping full binary releases or firmware images for every tiny change wastes bandwidth. Bytepatch builds compact delta patches using block-copy and insert operations, then applies them with strict bounds checking and a SHA-256 digest trailer so corrupted patches fail loudly.

**Stack:** Zig

**Status:** v0.9.0 development checkpoint (2021-06-20)

## Recent checkpoints
- v0.4.0 (2020-06-25): add patch decoder with COPY, INSERT, END opcodes and bounds checks
- v0.5.0 (2020-07-07): record add bytepatch CLI with diff and apply subcommands implementation notes in DEVLOG
- v0.6.0 (2020-10-19): add bytepatch CLI with diff and apply subcommands
- v0.7.0 (2020-10-29): outline index aligned old blocks and emit COPY operations for shared regions implementation notes in DEVLOG
- v0.8.0 (2021-06-17): index aligned old blocks and emit COPY operations for shared regions
- v0.9.0 (2021-06-20): polish extend matched COPY runs byte-by-byte beyond the initial block implementation notes in DEVLOG

## Next milestone
- v0.10.0: extend matched COPY runs byte-by-byte beyond the initial block
