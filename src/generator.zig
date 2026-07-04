const std = @import("std");

pub fn pwgen(io: std.Io, arena: std.mem.Allocator, chars: []const u8, length: usize) ![]const u8 {

    // raise errors if invalid length or charset
    if (chars.len == 0) {
        return error.EmptyCharset;
    }
    if (length > 255) {
        return error.InvalidLength;
    }

    // init random generator
    const source: std.Random.IoSource = .{ .io = io };
    const rand = source.interface();

    var password: std.ArrayList(u8) = .empty;
    errdefer password.deinit(arena);

    // generate a random index, fetch the value stored at that index from the charset, and add it to the password
    const chars_size = chars.len;
    for (0..length) |_| {
        const random_index = rand.uintLessThan(usize, chars_size);
        const new_character = chars[random_index];
        try password.append(arena, new_character);
    }

    return password.toOwnedSlice(arena);
}

pub fn calc_entropy(chars_len: usize, length: usize) !usize {
    if (chars_len == 0) {
        return error.EmptyCharset;
    }
    // entropy calculated by length of password * log_2 (size of character set)
    const entropy = length * std.math.log2(chars_len);
    return entropy;
}

test "generates correct length" {
    const io = std.testing.io;
    const arena = std.testing.allocator;
    const chars = "abcdefghijklmnopqrstuvwxyz";
    const length = 32;
    const pwd = try pwgen(io, arena, chars, length);
    defer arena.free(pwd);
    try std.testing.expectEqual(length, pwd.len);
}

test "rejects invalid length" {
    const io = std.testing.io;
    const arena = std.testing.allocator;
    const chars = "abcdefghijklmnopqrstuvwxyz";
    const length = 256;
    try std.testing.expectError(error.InvalidLength, pwgen(io, arena, chars, length));
}

test "only uses allowed characters" {
    const io = std.testing.io;
    const arena = std.testing.allocator;
    const length = 16;
    const chars = "abcdefghijklmnopqrstuvwxyz";
    const pwd = try pwgen(io, arena, chars, length);
    defer arena.free(pwd);
    for (pwd) |c| {
        try std.testing.expect(std.mem.indexOfScalar(u8, chars, c) != null);
    }
}

test "rejects empty charset" {
    const io = std.testing.io;
    const arena = std.testing.allocator;
    const length = 16;
    const chars = "";
    try std.testing.expectError(error.EmptyCharset, pwgen(io, arena, chars, length));
}

test "generates correct default entropy" {
    const length = 16;
    const charset_len = 79;
    const entropy = try calc_entropy(charset_len, length);
    try std.testing.expectEqual(96, entropy);
}

test "entropy rejects empty charset" {
    const length = 16;
    const charset_len = 0;
    try std.testing.expectError(error.EmptyCharset, calc_entropy(charset_len, length));
}
