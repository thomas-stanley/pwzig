const std = @import("std");

pub fn pwgen(io: std.Io, arena: std.mem.Allocator, chars: []const u8, length: usize) ![]const u8 {
    const source: std.Random.IoSource = .{ .io = io };
    const rand = source.interface();

    var password: std.ArrayList(u8) = .empty;
    errdefer password.deinit(arena);

    const chars_size = chars.len;
    for (0..length) |_| {
        const random_index = rand.uintLessThan(usize, chars_size);
        const new_character = chars[random_index];
        try password.append(arena, new_character);
    }

    return password.toOwnedSlice(arena);
}
