const std = @import("std");
const patch = @import("patch.zig");

const max_input = 256 * 1024 * 1024;

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();
    const args = try std.process.argsAlloc(allocator);
    defer std.process.argsFree(allocator, args);
    if (args.len != 5) {
        std.io.getStdErr().writer().writeAll("usage: bytepatch <diff|apply> <old> <new-or-patch> <out>\n") catch {};
        std.process.exit(64);
    }
    const cwd = std.fs.cwd();
    const left = try cwd.readFileAlloc(allocator, args[2], max_input);
    defer allocator.free(left);
    const right = try cwd.readFileAlloc(allocator, args[3], max_input);
    defer allocator.free(right);
    const result = if (std.mem.eql(u8, args[1], "diff"))
        (try patch.makePatch(allocator, left, right))
    else
        (try patch.applyPatch(allocator, left, right));
    defer allocator.free(result);
    try cwd.writeFile(.{ .sub_path = args[4], .data = result });
    try std.io.getStdOut().writer().print("bytepatch: wrote {d} bytes to {s}\n", .{ result.len, args[4] });
}
