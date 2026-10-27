const std = @import("std");
const patch = @import("patch.zig");

const allocator = std.testing.allocator;

test "roundtrip shares aligned blocks and shrinks output" {
    const old = "alpha beta gamma delta epsilon zeta eta theta iota kappa lambda mu nu xi omicron";
    const new = "HEADER: alpha beta gamma delta NEW-INSERT epsilon zeta eta theta iota kappa lambda mu nu xi omicron TAIL";
    const p = try patch.makePatch(allocator, old, new);
    defer allocator.free(p);
    const rebuilt = try patch.applyPatch(allocator, old, p);
    defer allocator.free(rebuilt);
    try std.testing.expectEqualSlices(u8, new, rebuilt);
    try std.testing.expect(p.len < new.len);
}

test "detects corrupted checksum and bad magic" {
    const old = "0123456789abcdef0123456789abcdef";
    const new = "0123456789abcdefCHANGED-0123456789abcdef";
    const p = try patch.makePatch(allocator, old, new);
    defer allocator.free(p);
    const corrupted = try allocator.dupe(u8, p);
    defer allocator.free(corrupted);
    corrupted[corrupted.len - 1] ^= 0x5a;
    try std.testing.expectError(error.ChecksumMismatch, patch.applyPatch(allocator, old, corrupted));
    const bad_magic = try allocator.dupe(u8, p);
    defer allocator.free(bad_magic);
    bad_magic[0] = 'X';
    try std.testing.expectError(error.InvalidPatch, patch.applyPatch(allocator, old, bad_magic));
}

test "rejects truncated patches and trailing garbage" {
    const old = "0123456789abcdef0123456789abcdef";
    const new = "0123456789abcdef0123456789abcdef!";
    const p = try patch.makePatch(allocator, old, new);
    defer allocator.free(p);
    try std.testing.expectError(error.InvalidPatch, patch.applyPatch(allocator, old, p[0 .. p.len - 1]));
    const padded = try allocator.alloc(u8, p.len + 1);
    defer allocator.free(padded);
    @memcpy(padded[0..p.len], p);
    padded[p.len] = 0;
    try std.testing.expectError(error.InvalidPatch, patch.applyPatch(allocator, old, padded));
}
