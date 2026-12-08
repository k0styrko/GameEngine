const std = @import("std");
const sdl = @import("sdl");
const log = @import("../logger/logger.zig");

pub const WindowConfig = struct {
    title: [:0]const u8 = "Engine Window",
    width: c_int = 1280,
    height: c_int = 720,
    resizable: bool = true,
};

pub const Window = struct {
    handle: ?*sdl.SDL_Window = null,
    width: i32,
    height: i32,
    pixel_width: i32,
    pixel_height: i32,
    should_close: bool = false,

    pub fn init(cfg: WindowConfig) !Window {
        var flags: sdl.SDL_WindowFlags = 0;
        if (cfg.resizable) {
            flags |= sdl.SDL_WINDOW_RESIZABLE;
        }

        const raw = sdl.SDL_CreateWindow(
            cfg.title.ptr,
            cfg.width,
            cfg.height,
            flags,
        ) orelse {
            log.err("window.zig","SDL_CreateWindow failed: {s}", .{sdl.SDL_GetError()});
            return error.WindowCreateFailed;
        };

        var w: c_int = cfg.width;
        var h: c_int = cfg.height;
        _ = sdl.SDL_GetWindowSize(raw, &w, &h);

        var wp: c_int = cfg.width;
        var hp: c_int = cfg.height;
        _ = sdl.SDL_GetWindowSizeInPixels(raw, &wp, &hp);
        return .{
            .handle = raw,
            .width = @intCast(w),
            .height = @intCast(h),
            .pixel_width = @intCast(wp),
            .pixel_height = @intCast(hp),
            .should_close = false,
        };
    }

    pub fn deinit(self: *Window) void {
        if (self.handle) |win| {
            sdl.SDL_DestroyWindow(win);
            self.handle = null;
        }
    }

    pub fn id(self: *const Window) ?sdl.SDL_WindowID {
        const win = self.handle orelse return null;
        return sdl.SDL_GetWindowID(win);
    }

    pub fn onResize(self: *Window, new_w: i32, new_h: i32) void {
        self.width = new_w;
        self.height = new_h;
    }

    pub fn onResizePixel(self: *Window, new_w: i32, new_h: i32) void {
        self.pixel_width = new_w;
        self.pixel_height = new_h;
    }

    pub fn requestClose(self: *Window) void {
        self.should_close = true;
    }
};
