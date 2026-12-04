const std = @import("std");

pub const Level = enum(u8) {
    debug = 0,
    info = 1,
    warn = 2,
    err = 3,

    pub fn label(self: Level) []const u8 {
        return switch (self) {
            .debug => "DEBUG",
            .info => "INFO",
            .warn => "WARN",
            .err => "ERROR",
        };
    }

    pub fn ansiColor(self: Level) []const u8 {
        return switch (self) {
            .debug => "\x1b[36m", // cyan
            .info => "\x1b[32m", // green
            .warn => "\x1b[33m", // yellow
            .err => "\x1b[31m", // red
        };
    }
};

var min_level: Level = .debug;

pub fn setLevel(level: Level) void {
    min_level = level;
}

pub fn getLevel() Level {
    return min_level;
}

fn logFmt(level: Level, source: []const u8, comptime fmt: []const u8, args: anytype) void {
    if (@backingInt(level) < @backingInt(min_level)) return;

    var buf: [512]u8 = undefined;
    const msg = std.fmt.bufPrint(&buf, fmt, args) catch |e| switch (e) {
        error.NoSpaceLeft => buf[0..],
    };

    std.debug.print("{s}[{s}] [{s}] {s}\x1b[0m\n", .{
        level.ansiColor(),
        level.label(),
        source,
        msg,
    });
}

pub fn debug(source: []const u8, comptime fmt: []const u8, args: anytype) void {
    logFmt(.debug, source, fmt, args);
}

pub fn info(source: []const u8, comptime fmt: []const u8, args: anytype) void {
    logFmt(.info, source, fmt, args);
}

pub fn warn(source: []const u8, comptime fmt: []const u8, args: anytype) void {
    logFmt(.warn, source, fmt, args);
}

pub fn err(source: []const u8, comptime fmt: []const u8, args: anytype) void {
    logFmt(.err, source, fmt, args);
}
