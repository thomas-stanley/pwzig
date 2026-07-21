const std = @import("std");
const options = @import("options.zig");

pub fn build_charset(arena: std.mem.Allocator, char_options: options.Options) ![]const u8 {
    const lowercase = "abcdefghijklmnopqrstuvwxyz";
    const uppercase = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    const numbers = "0123456789";
    const symbols = "!@#$%^&*()[]{}<>?";

    // append to the charset based on the bool values in options
    var charset: std.ArrayList(u8) = .empty;
    errdefer charset.deinit(arena);

    if (char_options.lowercase) try charset.appendSlice(arena, lowercase);
    if (char_options.uppercase) try charset.appendSlice(arena, uppercase);
    if (char_options.numbers) try charset.appendSlice(arena, numbers);
    if (char_options.symbols) try charset.appendSlice(arena, symbols);

    return charset.toOwnedSlice(arena);
}
