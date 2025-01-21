const std = @import("std");
const patch = @import("patch.zig");

const max_input = 256 * 1024 * 1024;

fn usage() void {
    std.io.getStdErr().writer().writeAll(
        "usage: bytepatch <diff|apply> <old> <new-or-patch> <out>\n" ++
            "  bytepatch diff  <old> <new>   <patch>\n" ++
            "  bytepatch apply <old> <patch> <out>\n",
    ) catch {};
}

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();
    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);
    if (args.len != 5) {
        usage();
        std.process.exit(64);
    }
    const cwd = std.fs.cwd();
    const left = try cwd.readFileAlloc(allocator, args[2], max_input);
    defer allocator.free(left);
    var result: []u8 = undefined;
    if (std.mem.eql(u8, args[1], "diff")) {
        const right = try cwd.readFileAlloc(allocator, args[3], max_input);
        defer allocator.free(right);
        result = try patch.makePatch(allocator, left, right);
    } else if (std.mem.eql(u8, args[1], "apply")) {
        const patch_bytes = try cwd.readFileAlloc(allocator, args[3], max_input);
        defer allocator.free(patch_bytes);
        result = patch.applyPatch(allocator, left, patch_bytes) catch |err| {
            std.io.getStdErr().writer().print("bytepatch: apply failed: {s}\n", .{@errorName(err)}) catch {};
            std.process.exit(1);
        };
    } else {
        usage();
        std.process.exit(64);
    }
    defer allocator.free(result);
    try cwd.writeFile(.{ .sub_path = args[4], .data = result });
    try std.io.getStdOut().writer().print("bytepatch: {s} wrote {d} bytes to {s}\n", .{ args[1], result.len, args[4] });
}
