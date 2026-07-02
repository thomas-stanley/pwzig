const std = @import("std");
const options = @import("options.zig");

// to add: -l and --length, -h and --help, --no-lower, --no-upper, --no-numbers, --no-symbols

pub fn arg_parse(args_const: std.process.Args.Iterator) !options.Options {
    var args = args_const;
    _ = args.next(); // Executable name

    var user_options = options.Options{};

    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "-l") or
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
