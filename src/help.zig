// struct for each flag: short for -letter, long for --word, help for information about the flag
const Flag = struct {
    short: ?[]const u8,
    long: []const u8,
    help: []const u8,
};

pub const flags = [_]Flag{
    .{ .short = "h", .long = "help", .help = "Show help" },
    .{ .short = "e", .long = "show-entropy", .help = "Show entropy of generated password, in bits" },
    .{ .short = "l", .long = "length", .help = "Password length; must be followed by a positive integer less than 256; defaults to 16 if flag not used" },
    .{ .short = null, .long = "no-lower", .help = "Disable lowercase letters" },
    .{ .short = null, .long = "no-upper", .help = "Disable uppercase letters" },
    .{ .short = null, .long = "no-numbers", .help = "Disable numbers" },
    .{ .short = null, .long = "no-symbols", .help = "Disable symbols" },
};
