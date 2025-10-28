const std = @import("std");
const Writer = std.io.Writer;

pub const Style = enum {
    /// \x1b[0m
    reset,

    /// \x1b[1m
    bold,

    /// \x1b[2m
    dim,

    /// \x1b[3m
    italic,

    /// \x1b[4m
    underline,

    /// \x1b[5m
    blinking,

    /// \x1b[7m
    inverse,

    /// \x1b[8m
    hidden,

    /// \x1b[9m
    strikethrough,

    pub fn to_string(self: Style) []const u8 {
        switch (self) {
            .reset => "0",
            .bold => "1",
            .dim => "2",
            .italic => "3",
            .underline => "4",
            .blinking => "5",
            .inverse => "7",
            .hidden => "8",
            .strikethrough => "9",
        }
    }
};

pub const ColorTarget = enum { fg, bg };

pub const Color = enum {
    /// fg 30, bg 40
    black,

    /// fg 31, bg 41
    red,

    /// fg 32, bg 42
    green,

    /// fg 33, bg 43
    yellow,

    /// fg 34, bg 44
    blue,

    /// fg 35, bg 45
    magenta,

    /// fg 36, bg 46
    cyan,

    /// fg 37, bg 47
    white,

    /// fg 39, bg 49
    default,

    pub fn to_string(self: Color, target: ColorTarget) []const u8 {
        return switch (self) {
            .black => if (target == .fg) "30" else "40",
            .red => if (target == .fg) "31" else "41",
            .green => if (target == .fg) "32" else "42",
            .yellow => if (target == .fg) "33" else "43",
            .blue => if (target == .fg) "34" else "44",
            .magenta => if (target == .fg) "35" else "45",
            .cyan => if (target == .fg) "36" else "46",
            .white => if (target == .fg) "37" else "47",
            .default => if (target == .fg) "39" else "49",
        };
    }
};

pub const Config = struct {
    /// Reset is enabled by default
    /// The reset sequence is automatically applied to the end of the format string unless set to `false`
    reset: bool,

    bold: bool,
    dim: bool,
    italic: bool,
    underline: bool,
    blinking: bool,
    inverse: bool,
    hidden: bool,
    strikethrough: bool,

    fg: Color,
    bg: Color,
}{
    .reset = true,

    .bold = false,
    .dim = false,
    .italic = false,
    .underline = false,
    .blinking = false,
    .inverse = false,
    .hidden = false,
    .strikethrough = false,

    .fg = Color.default,
    .bg = Color.default,
};

pub const Anzi = struct {
    config: Config,
    writer: *Writer,

    const Self = @This();

    pub fn print(self: Self, comptime fmt: []const u8, args: anytype) !void {
        try self.writer.print(
            fmt ++ if (self.config.reset) "\x1b[0m" else "",
            args,
        );
    }

    /// Same as `print`, but inserts a newline at the end of the printed buffer
    pub fn println(self: Self, comptime fmt: []const u8, args: anytype) !void {
        _ = self;
        _ = fmt;
        _ = args;
        @panic("TODO");
    }
};

pub fn with(writer: *Writer, config: Config) Anzi {
    return Anzi{ .writer = writer, .config = config };
}

test "root fuck fuck fuck" {
    var buf: [1024]u8 = undefined;
    var stderr_writer = std.fs.File.stderr().writer(&buf);
    const stderr = &stderr_writer.interface;

    try stderr.writeAll("\x1b[5mHello, world!\x1b[0m\n");
    try stderr.flush();
    const color: Color = .black;
    const color_str = color.to_string(.fg);
    std.debug.print("{s}\n", .{color_str});
}
