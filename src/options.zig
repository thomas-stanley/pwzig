pub const Options = struct {
    help: bool = false,
    entropy: bool = false,

    length: usize = 16,
    lowercase: bool = true,
    uppercase: bool = true,
    numbers: bool = true,
    symbols: bool = true,
};
