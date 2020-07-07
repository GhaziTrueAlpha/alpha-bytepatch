# Bytepatch: aligned-block binary delta patches with SHA-256 trailers

> Shipping full binary releases or firmware images for every tiny change wastes bandwidth. Bytepatch builds compact delta patches using block-copy and insert operations, then applies them with strict bounds checking and a SHA-256 digest trailer so corrupted patches fail loudly.

**Stack:** Zig

**Status:** v0.5.0 development checkpoint (2020-07-07)

## Recent checkpoints
- v0.1.0 (2020-01-26): add patch error set, magic constant, and LEB128 varint codec
- v0.2.0 (2020-02-07): review implement insert-only patch encoder with digest trailer implementation notes in DEVLOG
- v0.3.0 (2020-05-06): implement insert-only patch encoder with digest trailer
- v0.4.0 (2020-06-25): add patch decoder with COPY, INSERT, END opcodes and bounds checks
- v0.5.0 (2020-07-07): record add bytepatch CLI with diff and apply subcommands implementation notes in DEVLOG

## Next milestone
- v0.6.0: add bytepatch CLI with diff and apply subcommands
