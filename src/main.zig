const std = @import("std");
const cli = @import("cli.zig");
const charset = @import("charset.zig");
const generator = @import("generator.zig");
pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();
    const args = init.minimal.args.iterate();

    const options = try cli.arg_parse(args);
    const chars = try charset.buildCharset(arena, options);
    const pwd = try generator.pwgen(io, arena, chars, options.length);

    var stdout_writer = std.Io.File.stdout().writer(io, &.{});
    const stdout = &stdout_writer.interface;
    try stdout.print("{s}\n", .{pwd});
    try stdout.flush();
}
