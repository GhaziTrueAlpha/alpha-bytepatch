# Bytepatch: aligned-block binary delta patches with SHA-256 trailers

> Shipping full binary releases or firmware images for every tiny change wastes bandwidth. Bytepatch builds compact delta patches using block-copy and insert operations, then applies them with strict bounds checking and a SHA-256 digest trailer so corrupted patches fail loudly.

**Stack:** Zig

**Status:** v0.7.0 development checkpoint (2020-10-29)

## Recent checkpoints
- v0.2.0 (2020-02-07): review implement insert-only patch encoder with digest trailer implementation notes in DEVLOG
- v0.3.0 (2020-05-06): implement insert-only patch encoder with digest trailer
- v0.4.0 (2020-06-25): add patch decoder with COPY, INSERT, END opcodes and bounds checks
- v0.5.0 (2020-07-07): record add bytepatch CLI with diff and apply subcommands implementation notes in DEVLOG
- v0.6.0 (2020-10-19): add bytepatch CLI with diff and apply subcommands
- v0.7.0 (2020-10-29): outline index aligned old blocks and emit COPY operations for shared regions implementation notes in DEVLOG

## Next milestone
- v0.8.0: index aligned old blocks and emit COPY operations for shared regions
