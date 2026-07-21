const std = @import("std");
const cli = @import("cli.zig");
const help = @import("help.zig");
const charset = @import("charset.zig");
const generator = @import("generator.zig");
pub fn main(init: std.process.Init) !void {
    // init io, memory, and cli arguments
    const io = init.io;
    const arena = init.arena.allocator();
    const args = init.minimal.args.iterate();

    // init stdout writer
    var stdout_writer = std.Io.File.stdout().writer(io, &.{});
    const stdout = &stdout_writer.interface;

    // parse args and if help flag then display help text, otherwise generate password
    const options = try cli.arg_parse(args);
    if (options.help) {
        try help.help_text(stdout);
    } else {
        const chars = try charset.build_charset(arena, options);
        const pwd = try generator.pwgen(io, arena, chars, options.length);
        try stdout.print("{s}\n", .{pwd});
        if (options.entropy) {
            const entropy = try generator.calc_entropy(chars.len, options.length);
            try stdout.print("Entropy: {d} bits\n", .{entropy});
        }
    }
}
