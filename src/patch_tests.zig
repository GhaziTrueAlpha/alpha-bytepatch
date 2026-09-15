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
