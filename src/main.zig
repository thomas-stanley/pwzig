const std = @import("std");
const cli = @import("cli.zig");
const charset = @import("charset.zig");
const generator = @import("generator.zig");
pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const arena = init.arena.allocator();
    const args = init.minimal.args.iterate();

    var stdout_writer = std.Io.File.stdout().writer(io, &.{});
    const stdout = &stdout_writer.interface;

    const options = try cli.arg_parse(args);
    if (options.help) {
        try cli.help_text(stdout);
    } else {
        const chars = try charset.buildCharset(arena, options);
        const pwd = try generator.pwgen(io, arena, chars, options.length);
        try stdout.print("{s}\n", .{pwd});
    }
}
