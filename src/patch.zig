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

pub fn applyPatch(allocator: std.mem.Allocator, old: []const u8, patch: []const u8) ![]u8 {
    if (patch.len < magic.len + 33 or !std.mem.eql(u8, patch[0..magic.len], magic)) return error.InvalidPatch;
    var out = std.ArrayList(u8).init(allocator);
    errdefer out.deinit();
    var pos: usize = magic.len;
    while (true) {
        if (pos >= patch.len) return error.InvalidPatch;
        const op = patch[pos];
        pos += 1;
        switch (op) {
            0 => break,
            1 => {
                const off = try readVarint(patch, &pos);
                const len = try readVarint(patch, &pos);
                if (off > old.len or len > old.len - off) return error.InvalidPatch;
                try out.appendSlice(old[off .. off + len]);
            },
            2 => {
                const len = try readVarint(patch, &pos);
                if (len > patch.len - pos) return error.InvalidPatch;
                try out.appendSlice(patch[pos .. pos + len]);
                pos += len;
            },
            else => return error.InvalidPatch,
        }
    }
    if (patch.len - pos != 32) return error.InvalidPatch;
    return out.toOwnedSlice();
}
