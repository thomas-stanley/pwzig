const std = @import("std");
const generator = @import("generator.zig");
pub fn main(init: std.process.Init) !void {
    const io = init.io;

    const pwd = generator.pwgen(io);

    var stdout_writer = std.Io.File.stdout().writer(io, &.{});
    const stdout = &stdout_writer.interface;
    try stdout.print("{s}\n", .{pwd});
    try stdout.flush();
}
