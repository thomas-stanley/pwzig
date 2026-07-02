const std = @import("std");

pub fn pwgen(io: std.Io) []const u8 {
    _ = io;
    const output: []const u8 = "password output";
    return output;
}
