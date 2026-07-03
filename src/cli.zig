const std = @import("std");
const options = @import("options.zig");

const Flag = struct {
    short: ?[]const u8,
    long: []const u8,
    help: []const u8,
};

const flags = [_]Flag{
    .{ .short = "h", .long = "help", .help = "Show help" },
    .{ .short = "l", .long = "length", .help = "Password length; must be followed by a positive integer less than 256" },
    .{ .short = null, .long = "no-lower", .help = "Disable lowercase letters" },
    .{ .short = null, .long = "no-upper", .help = "Disable uppercase letters" },
    .{ .short = null, .long = "no-numbers", .help = "Disable numbers" },
    .{ .short = null, .long = "no-symbols", .help = "Disable symbols" },
};

pub fn arg_parse(args_const: std.process.Args.Iterator) !options.Options {
    var args = args_const;
    _ = args.next(); // Executable name

    var user_options = options.Options{};

    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "-h") or
            std.mem.eql(u8, arg, "--help"))
        {
            user_options.help = true;
        } else if (std.mem.eql(u8, arg, "-l") or
            std.mem.eql(u8, arg, "--length"))
        {
            const length = args.next() orelse return error.MissingLengthValue;
            const int_length = try std.fmt.parseInt(u8, length, 10);
            user_options.length = int_length;
        } else if (std.mem.eql(u8, arg, "--no-lower")) {
            user_options.lowercase = false;
        } else if (std.mem.eql(u8, arg, "--no-upper")) {
            user_options.uppercase = false;
        } else if (std.mem.eql(u8, arg, "--no-numbers")) {
            user_options.numbers = false;
        } else if (std.mem.eql(u8, arg, "--no-symbols")) {
            user_options.symbols = false;
        } else {
            return error.InvalidArgument;
        }
    }

    if (!user_options.lowercase and
        !user_options.uppercase and
        !user_options.numbers and
        !user_options.symbols)
    {
        return error.EmptyCharset;
    }

    return user_options;
}

pub fn help_text(stdout: *std.Io.Writer) !void {
    try stdout.print("Usage: pwzig [OPTIONS]\n\n", .{});
    for (flags) |flag| {
        if (flag.short) |s| {
            try stdout.print("-{s}, --{s:<15}\t{s}\n", .{ s, flag.long, flag.help });
        } else {
            try stdout.print("    --{s:<15}\t{s}\n", .{ flag.long, flag.help });
        }
    }
}
