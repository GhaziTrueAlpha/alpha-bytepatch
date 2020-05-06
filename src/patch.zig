const std = @import("std");

pub const Error = error{
    InvalidPatch,
    ChecksumMismatch,
    OutOfMemory,
};

const magic = "ZBP1";
const block_size = 16;

fn writeVarint(out: *std.ArrayList(u8), value_in: usize) !void {
    var value = value_in;
    while (value >= 0x80) {
        try out.append(@as(u8, @intCast((value & 0x7f) | 0x80)));
        value >>= 7;
    }
    try out.append(@as(u8, @intCast(value)));
}

fn readVarint(data: []const u8, pos: *usize) Error!usize {
    var result: usize = 0;
    var shift: u6 = 0;
    while (true) {
        if (pos.* >= data.len) return error.InvalidPatch;
        const byte = data[pos.*];
        pos.* += 1;
        result |= @as(usize, byte & 0x7f) << shift;
        if ((byte & 0x80) == 0) return result;
        if (shift >= 56) return error.InvalidPatch;
        shift += 7;
    }
}

pub fn makePatch(allocator: std.mem.Allocator, old: []const u8, new: []const u8) ![]u8 {
    _ = old;
    var out = std.ArrayList(u8).init(allocator);
    errdefer out.deinit();
    try out.appendSlice(magic);
    if (new.len > 0) {
        try out.append(2);
        try writeVarint(&out, new.len);
        try out.appendSlice(new);
    }
    try out.append(0);
    var digest: [32]u8 = undefined;
    std.crypto.hash.sha2.Sha256.hash(new, &digest, .{});
    try out.appendSlice(&digest);
    return out.toOwnedSlice();
}
