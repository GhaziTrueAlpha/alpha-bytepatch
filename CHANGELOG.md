# Changelog

All notable milestones for this project. Versions match the commit timeline.

## v0.1.0 — 2020-01-26

- add patch error set, magic constant, and LEB128 varint codec

## v0.2.0 — 2020-02-07

- review implement insert-only patch encoder with digest trailer implementation notes in DEVLOG

## v0.3.0 — 2020-05-06

- implement insert-only patch encoder with digest trailer

## v0.4.0 — 2020-06-25

- add patch decoder with COPY, INSERT, END opcodes and bounds checks

## v0.5.0 — 2020-07-07

- record add bytepatch CLI with diff and apply subcommands implementation notes in DEVLOG

## v0.6.0 — 2020-10-19

- add bytepatch CLI with diff and apply subcommands

## v0.7.0 — 2020-10-29

- outline index aligned old blocks and emit COPY operations for shared regions implementation notes in DEVLOG

## v0.8.0 — 2021-06-17

- index aligned old blocks and emit COPY operations for shared regions

## v0.9.0 — 2021-06-20

- polish extend matched COPY runs byte-by-byte beyond the initial block implementation notes in DEVLOG

## v0.10.0 — 2023-10-14

- extend matched COPY runs byte-by-byte beyond the initial block

## v0.11.0 — 2024-11-23

- verify SHA-256 trailer during apply and reject corrupted patches

## v0.12.0 — 2024-12-03

- document polish CLI usage, error reporting, and distinct exit codes implementation notes in DEVLOG

## v0.13.0 — 2025-01-21

- polish CLI usage, error reporting, and distinct exit codes

## v0.14.0 — 2025-01-24

- capture add roundtrip test proving shared region patches shrink output implementation notes in DEVLOG

## v0.15.0 — 2026-09-15

- add roundtrip test proving shared region patches shrink output

## v0.16.0 — 2026-10-27

- test checksum corruption, bad magic, and truncated trailers

## v0.17.0 — 2026-11-02

- cover empty inputs, identical files, and trailing copy matches

## v1.0.0 — 2026-12-01

- cap patch output expansion and test overlong varint rejection

## License

MIT © 2026 Alpha Insiders
