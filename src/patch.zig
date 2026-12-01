const std = @import("std");

pub const Error = error{
    InvalidPatch,
    ChecksumMismatch,
    OutOfMemory,
};

const magic = "ZBP1";
const block_size = 16;
const max_output = 512 * 1024 * 1024;

const Match = struct {
    off: usize,
    len: usize,
};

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

fn hashBlock(b: []const u8) u64 {
    var h: u64 = 14695981039346656037;
    for (b[0..block_size]) |c| {
        h ^= c;
        h *%= 1099511628211;
    }
    return h;
}

pub fn makePatch(allocator: std.mem.Allocator, old: []const u8, new: []const u8) ![]u8 {
    var out = std.ArrayList(u8).init(allocator);
    errdefer out.deinit();
    try out.appendSlice(magic);
    var index = std.AutoHashMap(u64, usize).init(allocator);
    defer index.deinit();
    if (old.len >= block_size) {
        var i: usize = 0;
        while (i + block_size <= old.len) : (i += block_size) {
            try index.put(hashBlock(old[i..][0..block_size]), i);
        }
    }
    var pending = std.ArrayList(u8).init(allocator);
    defer pending.deinit();
    var pos: usize = 0;
    while (pos < new.len) {
        var matched: ?Match = null;
        if (new.len - pos >= block_size) {
            if (index.get(hashBlock(new[pos..][0..block_size]))) |off| {
                if (std.mem.eql(u8, old[off..][0..block_size], new[pos..][0..block_size])) {
                    var len: usize = block_size;
                    while (off + len < old.len and pos + len < new.len and old[off + len] == new[pos + len]) : (len += 1) {}
                    matched = Match{ .off = off, .len = len };
                }
            }
        }
        if (matched) |m| {
            if (pending.items.len > 0) {
                try out.append(2);
                try writeVarint(&out, pending.items.len);
                try out.appendSlice(pending.items);
                pending.clearRetainingCapacity();
            }
            try out.append(1);
            try writeVarint(&out, m.off);
            try writeVarint(&out, m.len);
            pos += m.len;
        } else {
            try pending.append(new[pos]);
            pos += 1;
        }
    }
    if (pending.items.len > 0) {
        try out.append(2);
        try writeVarint(&out, pending.items.len);
        try out.appendSlice(pending.items);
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
                if (out.items.len + len > max_output) return error.InvalidPatch;
                try out.appendSlice(old[off .. off + len]);
            },
            2 => {
                const len = try readVarint(patch, &pos);
                if (len > patch.len - pos) return error.InvalidPatch;
                if (out.items.len + len > max_output) return error.InvalidPatch;
                try out.appendSlice(patch[pos .. pos + len]);
                pos += len;
            },
            else => return error.InvalidPatch,
        }
    }
    if (patch.len - pos != 32) return error.InvalidPatch;
    var digest: [32]u8 = undefined;
    std.crypto.hash.sha2.Sha256.hash(out.items, &digest, .{});
    if (!std.mem.eql(u8, &digest, patch[pos..])) return error.ChecksumMismatch;
    return out.toOwnedSlice();
}
