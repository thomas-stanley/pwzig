const std = @import("std");
const options = @import("options.zig");
const charset = @import("charset.zig");
const generator = @import("generator.zig");
pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();

    const default_options = options.Options{};
    const chars = try charset.buildCharset(arena, default_options);
    const pwd = try generator.pwgen(io, arena, chars, default_options.length);

    var stdout_writer = std.Io.File.stdout().writer(io, &.{});
    const stdout = &stdout_writer.interface;
    try stdout.print("{s}\n", .{pwd});
    try stdout.flush();
}
