const std = @import("std");
const options = @import("options.zig");

// struct for each flag: short for -letter, long for --word, help for information about the flag
const Flag = struct {
    short: ?[]const u8,
    long: []const u8,
    help: []const u8,
};

const flags = [_]Flag{
    .{ .short = "h", .long = "help", .help = "Show help" },
    .{ .short = "e", .long = "show-entropy", .help = "Show entropy of generated password, in bits" },
    .{ .short = "l", .long = "length", .help = "Password length; must be followed by a positive integer less than 256" },
    .{ .short = null, .long = "no-lower", .help = "Disable lowercase letters" },
    .{ .short = null, .long = "no-upper", .help = "Disable uppercase letters" },
    .{ .short = null, .long = "no-numbers", .help = "Disable numbers" },
    .{ .short = null, .long = "no-symbols", .help = "Disable symbols" },
};

pub fn arg_parse(args_const: anytype) !options.Options {
    var args = args_const;
    _ = args.next(); // executable name

    // init default options
    var user_options = options.Options{};

    while (args.next()) |arg| {
        if (std.mem.eql(u8, arg, "-h") or
            std.mem.eql(u8, arg, "--help"))
        {
            user_options.help = true;
        } else if (std.mem.eql(u8, arg, "-e") or
            std.mem.eql(u8, arg, "--show-entropy"))
        {
            user_options.entropy = true;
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

    // reject if all charset restrictor flags are active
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
    // iterate through and display the information about each flag
    try stdout.print("Usage: pwzig [OPTIONS]\n\n", .{});
    for (flags) |flag| {
        if (flag.short) |s| {
            try stdout.print("-{s}, --{s:<15}\t{s}\n", .{ s, flag.long, flag.help });
        } else {
            try stdout.print("    --{s:<15}\t{s}\n", .{ flag.long, flag.help });
        }
    }
}

fn test_parse(command: []const u8) !options.Options {
    const arena = std.testing.allocator;
    var args = try std.process.Args.IteratorGeneral(.{}).init(arena, command);
    defer args.deinit();
    return arg_parse(args);
}

test "Processes default parameters" {
    const command = "pwzig";
    const output_options = try test_parse(command);

    try std.testing.expectEqual(options.Options{}, output_options);
}

test "Processes valid help flag" {
    const command = "pwzig -h";
    const output_options = try test_parse(command);

    try std.testing.expect(output_options.help);
}

test "Processes valid length flag" {
    const command = "pwzig -l 32";
    const output_options = try test_parse(command);

    try std.testing.expectEqual(@as(u8, 32), output_options.length);
    try std.testing.expect(!output_options.help);
    try std.testing.expect(!output_options.entropy);
    try std.testing.expect(output_options.lowercase);
    try std.testing.expect(output_options.uppercase);
    try std.testing.expect(output_options.numbers);
    try std.testing.expect(output_options.symbols);
}

test "Rejects too large length" {
    const command = "pwzig -l 256";

    try std.testing.expectError(error.Overflow, test_parse(command));
}

test "Rejects invalid length" {
    const command = "pwzig -l invalid";

    try std.testing.expectError(error.InvalidCharacter, test_parse(command));
}

test "Rejects missing length" {
    const command = "pwzig -l";

    try std.testing.expectError(error.MissingLengthValue, test_parse(command));
}

test "Processes valid charset restrictor flag" {
    const command = "pwzig --no-lower";
    const output_options = try test_parse(command);

    try std.testing.expect(!output_options.help);
    try std.testing.expect(!output_options.entropy);
    try std.testing.expect(!output_options.lowercase);
    try std.testing.expect(output_options.uppercase);
    try std.testing.expect(output_options.numbers);
    try std.testing.expect(output_options.symbols);
}

test "Rejects unknown flag" {
    const command = "pwzig unknownflag";

    try std.testing.expectError(error.InvalidArgument, test_parse(command));
}

test "Rejects all charset restrictions active" {
    const command = "pwzig --no-lower --no-upper --no-numbers --no-symbols";

    try std.testing.expectError(error.EmptyCharset, test_parse(command));
}
