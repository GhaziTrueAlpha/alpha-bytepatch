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

test "handles empty inputs, identical files, and trailing copies" {
    const empty = "";
    const hello = "hello bytepatch";
    const p1 = try patch.makePatch(allocator, empty, hello);
    defer allocator.free(p1);
    const r1 = try patch.applyPatch(allocator, empty, p1);
    defer allocator.free(r1);
    try std.testing.expectEqualSlices(u8, hello, r1);
    const block = "A0123456789abcde";
    const p2 = try patch.makePatch(allocator, block, block);
    defer allocator.free(p2);
    const r2 = try patch.applyPatch(allocator, block, p2);
    defer allocator.free(r2);
    try std.testing.expectEqualSlices(u8, block, r2);
    const p3 = try patch.makePatch(allocator, hello, empty);
    defer allocator.free(p3);
    const r3 = try patch.applyPatch(allocator, hello, p3);
    defer allocator.free(r3);
    try std.testing.expectEqual(@as(usize, 0), r3.len);
}

test "rejects overlong varint encoding" {
    const old = "payload";
    var bad = std.ArrayList(u8).init(allocator);
    defer bad.deinit();
    try bad.appendSlice("ZBP1");
    try bad.append(1);
    var i: usize = 0;
    while (i < 10) : (i += 1) try bad.append(0xff);
    try bad.append(0);
    var digest: [32]u8 = undefined;
    std.crypto.hash.sha2.Sha256.hash("payload", &digest, .{});
    try bad.appendSlice(&digest);
    try std.testing.expectError(error.InvalidPatch, patch.applyPatch(allocator, old, bad.items));
}
